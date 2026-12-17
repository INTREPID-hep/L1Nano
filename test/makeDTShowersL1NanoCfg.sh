#!/bin/bash
# Generate the cmsRun configs for the DT L1Nano (DT TPs + DT showers + L1 muons + GEN muons) with cmsDriver.
#
# Usage (from anywhere, after cmsenv):
#   ./makeDTShowersL1NanoCfg.sh          # writes the configs next to this script
#
# Outputs (naming as the other L1Nano configs: rerunL1noTT = re-emulate L1 without re-running the track trigger):
#   rerunL1noTT_DTShowers_cmssw<release>_cfg.py       production: all events, 4 threads (CRAB / submission tool)
#   rerunL1noTT_DTShowers_cmssw<release>_test_cfg.py  local test: 50 events of a Z'->mumu Spring24 PU200 file, 1 thread
#
# Re-emulates the full Phase-2 L1 (SimL1Emulator, no track trigger re-run) on Phase2Spring24 samples.
# No aging. Era/geometry/GT: Phase2C17I13M9 + ExtendedRun4D110 + auto:phase2_realistic_T35
# (T35 is the D110 GT in CMSSW_17_0_X; the T33 used in 15_1_X configs no longer exists).
# DT emulator settings: PhysicsTools/L1Nano/l1tPh2DTNano_cff.customiseDTEmulators

set -e

if [ -z "${CMSSW_BASE}" ]; then
    echo "ERROR: run cmsenv first" >&2
    exit 1
fi

cd "$(dirname "$0")"

# e.g. CMSSW_17_0_0_patch1 -> cmssw1700patch1
RELEASE_TAG=$(echo "${CMSSW_VERSION}" | sed -e 's/^CMSSW_//' -e 's/_\([0-9]\)/\1/g' -e 's/_//g')
CFG_BASE=rerunL1noTT_DTShowers_cmssw${RELEASE_TAG}

COMMON_OPTS=(
    -s L1,USER:PhysicsTools/L1Nano/l1tPh2DTNano_cff.l1tPh2DTNanoTask
    --era Phase2C17I13M9
    --geometry ExtendedRun4D110
    --conditions auto:phase2_realistic_T35
    --mc
    --eventcontent NANOAOD
    --datatier NANOAODSIM
    --customise PhysicsTools/L1Nano/l1tPh2DTNano_cff.addDTPh2L1Nano,PhysicsTools/L1Nano/l1tPh2DTNano_cff.customiseDTEmulators
    # drop the objects that are re-emulated here, to avoid mixing them up with the input ones
    --inputCommands "keep *, drop l1tPFJets_*_*_*, drop l1tTrackerMuons_l1tTkMuonsGmt*_*_HLT"
    # the TriggerResults (L1T_*, HLT_*, Flag_* branches) come from the INPUT file, not from the re-emulated L1
    --outputCommands "drop edmTriggerResults_*_*_*"
    --fileout file:L1Nano.root
    --no_exec
)

# Any file of the dataset: CRAB replaces the input files
PROD_INPUT=/store/mc/Phase2Spring24DIGIRECOMiniAOD/ZprimeToMuMu_M-6000_TuneCP5_14TeV-pythia8/GEN-SIM-DIGI-RAW-MINIAOD/PU200_Trk1GeV_140X_mcRun4_realistic_v4-v1/120000/05c718cf-1618-4f60-8b6b-d49a0da7df1f.root
TEST_INPUT=root://xrootd-cms.infn.it/${PROD_INPUT}

# Production
cmsDriver.py l1nanoDTShowers "${COMMON_OPTS[@]}" \
    --filein "${PROD_INPUT}" \
    -n -1 --nThreads 4 \
    --python_filename ${CFG_BASE}_cfg.py

# Local test
cmsDriver.py l1nanoDTShowers "${COMMON_OPTS[@]}" \
    --filein "${TEST_INPUT}" \
    -n 50 --nThreads 1 \
    --python_filename ${CFG_BASE}_test_cfg.py
