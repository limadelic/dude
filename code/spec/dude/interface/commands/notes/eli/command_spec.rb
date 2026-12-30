require_relative '../../../../../spec_helper'
require 'dude/interface/commands/notes/eli/command'

module Dude
  module Interface
    module Commands
      module Notes
        module Eli
          describe Command do
            let(:sut) { described_class.new(words, registry) }
            let(:run) { expect { sut.call } }
            let(:words) { %w[ls eli] }
            let(:registry) { Object.new }
            let(:selection) { Object.new }
            let(:blocks) { [['🦋 moth', [['moth.wasp', '  moth.wasp']]]] }
            let(:check) { Object.new }
            let(:roster) do
              { 'moth.wasp' => { 'dom' => 'moth', 'type' => 'solo' } }
            end
            let(:lines) do
              [
                '🦋 moth', '  moth.wasp', '    local/x has a date', '1 of 2 fail'
              ]
            end

            before do
              stub(Target::Selection)
                .new(words, registry) { selection }
              stub(selection).blocks { blocks }
              stub(registry).roster { roster }
              stub(Local::Checks::EliCheck).new(blocks, roster) { check }
              stub(check).lines { lines }
            end

            def exit_status(code)
              having_attributes(status: code)
            end

            describe '#call' do
              context 'when a dude fails' do
                before do
                  stub(check).failed? { true }
                  mock(Terminal).puts(lines)
                end

                let(:exit_1) { having_attributes(status: 1) }

                it('exits 1') { run.to raise_error(exit_1) }
              end

              context 'when no dude fails' do
                let(:lines) { ['0 of 1 fail'] }

                before do
                  stub(check).failed? { false }
                  mock(Terminal).puts(lines)
                end

                it('does not exit') { expect(sut.call).to be_nil }
              end

              context 'when color is a filter of eli' do
                let(:words) { %w[color eli] }
                let(:lines) { ['0 of 1 fail'] }

                before do
                  stub(check).failed? { false }
                  mock(Terminal).puts(lines)
                end

                it('checks the colored dudes') { expect(sut.call).to be_nil }
              end

              context 'when the word is global' do
                let(:words) { %w[eli global] }
                let(:native) { Object.new }

                before do
                  stub(Native).new('global') { native }
                  mock(native).call { 2 }
                end

                it('exits with the code of native') do
                  run.to raise_error(exit_status(2))
                end
              end

              context 'when a filter comes before the word global' do
                let(:words) { %w[ls eli global] }

                before do
                  mock(Terminal).warn(Helpers::Usage::TEXT)
                  dont_allow(Native).new
                end

                let(:exit_1) { having_attributes(status: 1) }

                it('exits 1') { run.to raise_error(exit_1) }
              end

              context 'when a filter comes before the word local' do
                let(:words) { %w[ls eli local] }
                let(:lines) { ['0 of 1 fail'] }

                before do
                  dont_allow(Target::Selection).new(words, registry)
                  stub(Target::Selection)
                    .new(%w[ls eli], registry) { selection }
                  stub(check).failed? { false }
                  mock(Terminal).puts(lines)
                end

                let(:result) { sut.call }

                it('checks the set like eli does') { expect(result).to be_nil }
              end

              context 'when a dom comes before the word local' do
                let(:words) { %w[dom fig eli local] }
                let(:lines) { ['0 of 1 fail'] }

                before do
                  dont_allow(Target::Selection).new(words, registry)
                  stub(Target::Selection)
                    .new(%w[dom fig eli], registry) do
                    selection
                  end
                  stub(check).failed? { false }
                  mock(Terminal).puts(lines)
                end

                let(:result) { sut.call }

                it('checks the dom like eli does') { expect(result).to be_nil }
              end

              context 'when the word is local' do
                let(:words) { %w[eli local] }
                let(:local) { Object.new }

                before do
                  stub(Local).new(registry) { local }
                  mock(local).call { 2 }
                  dont_allow(Native).new
                end

                it('exits with the code of local') do
                  run.to raise_error(exit_status(2))
                end
              end

              context 'when a named dude comes before the word local' do
                let(:words) { %w[@ lark eli local] }
                let(:lines) { ['0 of 1 fail'] }

                before do
                  stub(Target::Selection)
                    .new(%w[@ lark eli], registry) do
                    selection
                  end
                  stub(check).failed? { false }
                  mock(Terminal).puts(lines)
                end

                it('checks the named dude') { expect(sut.call).to be_nil }
              end

              context 'when a name comes after the word local' do
                let(:words) { %w[eli local lark] }
                let(:lines) { ['0 of 1 fail'] }

                before do
                  stub(Target::Selection)
                    .new(%w[@ lark], registry) { selection }
                  stub(check).failed? { false }
                  mock(Terminal).puts(lines)
                end

                it('checks the named dude') { expect(sut.call).to be_nil }
              end

              context(
                'when a filter comes before the word local and a name follows'
              ) do
                let(:words) { %w[ls eli local lark] }

                before do
                  mock(Terminal).warn(Helpers::Usage::TEXT)
                  dont_allow(Local).new
                end

                let(:exit_1) { having_attributes(status: 1) }

                it('exits 1') { run.to raise_error(exit_1) }
              end

              context 'when a named dude comes before the word global' do
                let(:words) { %w[@ lark eli global] }

                before do
                  mock(Terminal).warn(Helpers::Usage::TEXT)
                  dont_allow(Native).new
                end

                let(:exit_1) { having_attributes(status: 1) }

                it('exits 1') { run.to raise_error(exit_1) }
              end
            end
          end
        end
      end
    end
  end
end
