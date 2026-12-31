require_relative '../../spec_helper'
require 'dude/start/gems'

include Gem

module Dude
  module Start
    describe Gems do
      describe 'ruby' do
        before { stub(Gem).ruby { '/bin/ruby' } }

        it('is the ruby of the gems') { expect(Gems.ruby).to eq '/bin/ruby' }
      end

      describe 'bin' do
        before { stub(Gem).bindir { '/gems' } }

        it('is the bin folder of the gems') { expect(Gems.bin).to eq '/gems' }
      end

      describe 'version' do
        let(:spec) { Specification.new('duder', '1.2.3') }

        context 'when the gem is loaded' do
          before { stub(Gem).loaded_specs { { 'duder' => spec } } }

          it('is the version of the gem') { expect(Gems.version).to eq '1.2.3' }
        end

        context 'when the gem is not loaded' do
          before do
            stub(Gem).loaded_specs { {} }
            stub(Specification).load(Env::GEMSPEC) { spec }
          end

          it('is the gemspec version') { expect(Gems.version).to eq '1.2.3' }
        end
      end
    end
  end
end
