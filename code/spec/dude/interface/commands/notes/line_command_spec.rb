require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/notes/line_command'
require_relative '../../../../../lib/dude/interface/commands/notes/gig_command'

module Dude
  module Interface
    module Commands
      module Notes
        describe GigCommand do
          let(:sut) { described_class.new(words, registry) }
          let(:words) { %w[ls gig] }
          let(:registry) { Object.new }
          let(:selection) { Object.new }
          let(:parentage) { Object.new }
          let(:names) { ['wren', 'wren ⑂ sprig', 'lark', 'oak'] }
          let(:lines) { "wren  tends the yard\nlark  sings alone\n" }
          let(:texts) do
            {
              'wren.md' => 'tends the yard', 'lark.md' => 'sings alone',
              'oak.md' => 'runs the core'
            }
          end

          before do
            stub(registry).parentage { parentage }
            stub(Target::Selection).new(words, registry) { selection }
            stub(selection).dude_names { names }
            stub(parentage).origin('wren') { 'wren' }
            stub(parentage).origin('wren ⑂ sprig') { 'wren' }
            stub(parentage).origin('lark') { 'lark' }
            stub(parentage).origin('oak') { 'oak' }
            stub(parentage).kind('wren') { 'solo' }
            stub(parentage).kind('lark') { 'solo' }
            stub(parentage).kind('oak') { 'core' }
            stub(Local::Resolver).path_of('wren') { 'wren.md' }
            stub(Local::Resolver).path_of('lark') { 'lark.md' }
            stub(Local::Resolver).path_of('oak') { 'oak.md' }
            stub(Local::Resolver).parent_path('wren') { 'parent.md' }
            texts.each do |path, text|
              field = Object.new
              stub(Dudes::Talk::Field).new(path, 'gig') { field }
              stub(field).text { text }
            end
          end

          describe '#call' do
            context 'with a solo and a fork in the set' do
              before do
                mock(Terminal).puts('wren  tends the yard').ordered
                mock(Terminal).puts('lark  sings alone').ordered
              end

              it 'prints the line of each solo of a set, ' \
           'a fork shows its origin once' do
                sut.call
              end
            end

            context 'when a solo and its fork are both named' do
              let(:words) { %w[@ wren ⑂ sprig gig] }
              let(:names) { ['wren', 'wren ⑂ sprig'] }

              before { mock(Terminal).puts('wren  tends the yard') }

              it('prints the origin once') { sut.call }
            end

            context 'when a fork is named alone' do
              let(:words) { %w[@ wren ⑂ sprig gig] }
              let(:names) { ['wren ⑂ sprig'] }
              let(:texts) { { 'parent.md' => 'tends the yard' } }

              before { mock(Terminal).puts('wren  tends the yard') }

              it('prints the line of its origin') { sut.call }
            end

            context 'when only a fork is in the set, unnamed' do
              let(:names) { ['wren ⑂ sprig'] }

              before { dont_allow(Terminal).puts }

              it('prints nothing for a fork alone, unnamed') { sut.call }
            end

            context 'when only a core is in the set' do
              let(:names) { ['oak'] }

              before { dont_allow(Terminal).puts }

              it('prints nothing for a core alone') { sut.call }
            end

            context 'when the owner has no text' do
              let(:names) { ['lark'] }
              let(:texts) { { 'lark.md' => nil } }

              before { dont_allow(Terminal).puts }

              it('prints nothing for an owner with no text') { sut.call }
            end
          end
        end
      end
    end
  end
end
