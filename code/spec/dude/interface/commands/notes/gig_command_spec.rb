require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/notes/gig_command'

module Dude
  module Interface
    module Commands
      module Notes
        describe GigCommand do
          let(:sut) { described_class.new(words, registry) }
          let(:words) { %w[solos gig] }
          let(:registry) { Object.new }
          let(:selection) { Object.new }
          let(:parentage) { Object.new }
          let(:names) { %w[wren oak] }
          let(:texts) do
            {
              'wren.md' => 'tends the wren yard',
              'oak.md' => 'runs the oak core'
            }
          end

          before do
            stub(registry).parentage { parentage }
            stub(Target::Selection).new(words, registry) { selection }
            stub(selection).dude_names { names }
            stub(parentage).origin('wren') { 'wren' }
            stub(parentage).origin('oak') { 'oak' }
            stub(parentage).kind('wren') { 'solo' }
            stub(parentage).kind('oak') { 'core' }
            stub(Local::Resolver).path_of('wren') { 'wren.md' }
            stub(Local::Resolver).path_of('oak') { 'oak.md' }
            texts.each do |path, text|
              field = Object.new
              stub(Dudes::Talk::Field).new(path, 'gig') { field }
              stub(field).text { text }
            end
          end

          describe '#call' do
            context 'with a solo' do
              before { mock(Terminal).puts('wren  tends the wren yard') }

              it('prints the gig line of a solo') { sut.call }
            end

            context 'when only a core is in the set' do
              let(:names) { ['oak'] }

              before { dont_allow(Terminal).puts }

              it('prints nothing for a core alone') { sut.call }
            end
          end
        end
      end
    end
  end
end
