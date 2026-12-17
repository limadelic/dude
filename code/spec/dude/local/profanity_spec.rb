require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/profanity'

describe Dude::Local::Profanity do
  let(:sut) { described_class }
  table = {
    'fuck' => true, 'fucking' => true, 'fucked' => true,
    'motherfucker' => true, 'shit' => true, 'shitty' => true,
    'Shit' => true, 'bullshit' => true, 'cojones' => true,
    'cojonazos' => true, 'pinga' => true, 'repinga' => true,
    'puta' => true, 'putas' => true, 'mierda' => true, 'mofo' => true,
    'mofos' => true, 'this fucking parser' => true,
    'fuckin' => true, 'fucks' => true, 'fuckers' => true, 'pingas' => true,
    'shitake' => false, 'shiitake' => false, 'mofongo' => false,
    'computation' => false, 'reputable' => false, 'putative' => false,
    'Scunthorpe' => false, 'ship the parser' => false
  }

  describe '.in?' do
    table.each do |words, caught|
      it "#{caught ? 'catches' : 'passes'} #{words}" do
        expect(sut.in?(words)).to be(caught)
      end
    end
  end
end
