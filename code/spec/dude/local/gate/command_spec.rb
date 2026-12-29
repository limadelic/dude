require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/gate/command'

module Dude
  module Local
    module Gate
      describe Command do
        let(:sut) { described_class.new(words) }

        describe '#call' do
          context 'when the words start with assignments' do
            let(:words) { ['FOO=1', 'tee', 'x'] }

            it 'takes the command after them' do
              expect(sut.call).to eq(['tee', 'x'])
            end
          end

          context 'when env wraps the command with assignments and flags' do
            let(:words) { ['env', '-i', 'FOO=1', 'tee', 'x'] }

            it 'takes the command after the wrapper' do
              expect(sut.call).to eq(['tee', 'x'])
            end
          end

          context 'when sudo wraps the command with an option value' do
            let(:words) { ['sudo', '-u', 'root', 'tee', 'x'] }

            it 'takes the command after the option value' do
              expect(sut.call).to eq(['tee', 'x'])
            end
          end

          context 'when wrappers are nested' do
            let(:words) { ['nohup', 'nice', '-n', '5', 'tee', 'x'] }

            it 'takes the command after all wrappers' do
              expect(sut.call).to eq(['tee', 'x'])
            end
          end

          context 'when the command is not wrapped' do
            let(:words) { ['echo', 'x'] }

            it 'takes the words as they are' do
              expect(sut.call).to eq(['echo', 'x'])
            end
          end
        end
      end
    end
  end
end
