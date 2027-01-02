require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/renamed_flags'

require 'json'
require 'shellwords'

module Dude
  module Dudes
    module Moves
      describe RenamedFlags do
        let(:sut) { described_class.new('plum.dew', homes, agents) }
        let(:homes) { {} }
        let(:agents) { {} }
        let(:fig) { '/home/otter/dev/fig' }
        let(:plum) { '/home/otter/dev/plum' }

        def gives = sut.call(flags)

        describe '#call' do
          context 'with --name' do
            let(:flags) { %w[--name fig.wren --model opus] }
            let(:want) { %w[--name plum.dew --model opus] }

            it 'gives the value after --name the new name' do
              expect(gives).to eq(want)
            end
          end

          context 'with an agent that is not in agents' do
            let(:flags) { %w[--agent claude] }
            let(:want) { flags }

            it 'keeps the agent when it is not in agents' do
              expect(gives).to eq(want)
            end
          end

          context 'with an agent in agents' do
            let(:agents) { { 'wren' => 'dew' } }
            let(:flags) { %w[--agent wren] }
            let(:want) { %w[--agent dew] }

            it 'gives the agent its new name' do
              expect(gives).to eq(want)
            end
          end

          context 'with a home in homes' do
            let(:homes) { { fig => plum } }
            let(:flags) { ['--add-dir', fig] }
            let(:want) { ['--add-dir', plum] }

            it 'gives the value after --add-dir the new path' do
              expect(gives).to eq(want)
            end
          end

          context 'with a home that is gone' do
            let(:flags) { ['--add-dir', fig] }
            let(:want) { flags }

            it 'keeps the value after --add-dir' do
              expect(gives).to eq(want)
            end
          end

          context 'with a path that is the same folder as a home' do
            let(:homes) { { fig => plum } }
            let(:same) { "#{fig}/." }
            let(:flags) { ['--add-dir', same] }
            let(:want) { ['--add-dir', plum] }

            before { stub(Files).identical?(same, fig) { true } }

            it 'gives the same folder the new path' do
              expect(gives).to eq(want)
            end
          end

          context 'with a home in the hooks of --settings' do
            let(:homes) { { fig => plum } }
            let(:text) { %({"hooks":"dude home_file #{fig}/CLAUDE.md"}) }
            let(:flags) { ['--settings', text] }
            let(:want) { ['--settings', text.gsub(fig, plum)] }

            it 'gives the hook paths the new home' do
              expect(gives).to eq(want)
            end
          end

          context 'with a list of hook paths in --settings' do
            let(:homes) { { fig => plum } }
            let(:text) { JSON.generate(["#{fig}/CLAUDE.md"]) }
            let(:moved) { JSON.generate(["#{plum}/CLAUDE.md"]) }
            let(:flags) { ['--settings', text] }
            let(:want) { ['--settings', moved] }

            it 'gives each hook path the new home' do
              expect(gives).to eq(want)
            end
          end

          context 'with a path that only starts like a home' do
            let(:homes) { { fig => plum } }
            let(:text) { %({"hooks":"dude home_file #{fig}2/CLAUDE.md"}) }
            let(:flags) { ['--settings', text] }
            let(:want) { flags }

            it 'keeps the path' do
              expect(gives).to eq(want)
            end
          end

          context 'with a fork home with a space and a fork mark in a hook' do
            let(:fork) { '/home/otter/dude ⑂ fig' }
            let(:homes) { { fork => '/home/otter/dude ⑂ plum' } }
            let(:text) { JSON.generate('hooks' => hook("#{fork}/CLAUDE.md")) }
            let(:moved) do
              JSON.generate('hooks' => hook("#{homes[fork]}/CLAUDE.md"))
            end
            let(:flags) { ['--settings', text] }
            let(:want) { ['--settings', moved] }

            def hook(path) = Shellwords.join(['/bin/dude', 'home_file', path])

            it 'gives the escaped hook path the new home' do
              expect(gives).to eq(want)
            end
          end

          context 'with a value that is not JSON' do
            let(:flags) { ['--settings', 'not json'] }
            let(:want) { flags }

            it 'keeps the value that is not JSON' do
              expect(gives).to eq(want)
            end
          end

          context 'with a home that is not after --add-dir' do
            let(:homes) { { fig => plum } }
            let(:flags) { ['--settings', fig] }
            let(:want) { flags }

            it 'keeps a home that is not after --add-dir' do
              expect(gives).to eq(want)
            end
          end

          context 'with a number in --settings' do
            let(:flags) { ['--settings', '{"limit":3}'] }

            it('keeps the number') { expect(gives).to eq(flags) }
          end

          context 'with no flags' do
            let(:flags) { [] }
            let(:want) { [] }

            it 'gives no flags for no flags' do
              expect(gives).to eq(want)
            end
          end
        end

        describe '#agent' do
          let(:agents) { { 'wren' => 'dew' } }

          it 'gives the agent in agents its new name' do
            expect(sut.agent('wren')).to eq('dew')
          end

          it 'keeps the agent that is not in agents' do
            expect(sut.agent('claude')).to eq('claude')
          end
        end
      end
    end
  end
end
