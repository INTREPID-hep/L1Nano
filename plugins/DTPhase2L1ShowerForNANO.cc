// -*- C++ -*-
//
// Class:      DTPhase2L1ShowerForNANO
//
/**\class DTPhase2L1ShowerForNANO DTPhase2L1ShowerForNANO.cc PhysicsTools/L1Nano/plugins/DTPhase2L1ShowerForNANO.cc

 Description: Converter to add the DT Phase-2 shower primitives to L1NANO.

 Implementation:
   The shower producer (dtTriggerPhase2Shower) stores an L1Phase2MuDTShowerContainer, i.e. a class that
   holds the std::vector<L1Phase2MuDTShower> as a private member. The NanoAOD table producers read their
   input as edm::View<T>, which only works on sequence products (std::vector<T>, ...). This module copies
   the content of the container into a plain std::vector<L1Phase2MuDTShower> so that
   SimpleCollectionFlatTableProducer<L1Phase2MuDTShower> can read it.
   Requires the dictionary edm::Wrapper<std::vector<L1Phase2MuDTShower> > in DataFormats/L1DTTrackFinder.
*/

#include <memory>
#include <vector>

#include "FWCore/Framework/interface/global/EDProducer.h"
#include "FWCore/Framework/interface/Event.h"
#include "FWCore/Framework/interface/MakerMacros.h"
#include "FWCore/ParameterSet/interface/ParameterSet.h"
#include "FWCore/ParameterSet/interface/ConfigurationDescriptions.h"
#include "FWCore/ParameterSet/interface/ParameterSetDescription.h"
#include "FWCore/Utilities/interface/InputTag.h"

#include "DataFormats/L1DTTrackFinder/interface/L1Phase2MuDTShower.h"
#include "DataFormats/L1DTTrackFinder/interface/L1Phase2MuDTShowerContainer.h"

class DTPhase2L1ShowerForNANO : public edm::global::EDProducer<> {
public:
  explicit DTPhase2L1ShowerForNANO(const edm::ParameterSet&);

  static void fillDescriptions(edm::ConfigurationDescriptions& descriptions);

private:
  void produce(edm::StreamID, edm::Event&, const edm::EventSetup&) const override;

  const edm::EDGetTokenT<L1Phase2MuDTShowerContainer> showerToken_;
  const edm::EDPutTokenT<std::vector<L1Phase2MuDTShower>> putToken_;
};

DTPhase2L1ShowerForNANO::DTPhase2L1ShowerForNANO(const edm::ParameterSet& iConfig)
    : showerToken_(consumes<L1Phase2MuDTShowerContainer>(iConfig.getParameter<edm::InputTag>("src"))),
      putToken_(produces<std::vector<L1Phase2MuDTShower>>("muL1P2DTShowers")) {}

void DTPhase2L1ShowerForNANO::produce(edm::StreamID, edm::Event& iEvent, const edm::EventSetup&) const {
  std::vector<L1Phase2MuDTShower> showers;

  // If the input is missing (e.g. shower producer not run), store an empty collection
  if (auto handle = iEvent.getHandle(showerToken_); handle.isValid()) {
    showers = *(handle->getContainer());
  }

  iEvent.emplace(putToken_, std::move(showers));
}

void DTPhase2L1ShowerForNANO::fillDescriptions(edm::ConfigurationDescriptions& descriptions) {
  edm::ParameterSetDescription desc;
  desc.add<edm::InputTag>("src", edm::InputTag("dtTriggerPhase2Shower"))
      ->setComment("L1Phase2MuDTShowerContainer produced by the DT Phase-2 shower producer");
  descriptions.add("dtPhase2L1ShowerForNANO", desc);
}

DEFINE_FWK_MODULE(DTPhase2L1ShowerForNANO);
