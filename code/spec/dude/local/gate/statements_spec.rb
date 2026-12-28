require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/gate/statements'

module Dude
  module Local
    module Gate
      describe Statements do
        let(:sut) { described_class.new(command) }

        describe '#call' do
          context 'when a substitution is outside quotes' do
            let(:command) { 'echo x$(tee y)' }

            it 'breaks the command at the substitution' do
              expect(sut.call).to eq(['echo x', 'tee y'])
            end
          end

          context 'when a substitution is inside double quotes' do
            let(:command) { 'echo "$(tee y)"' }

            it 'breaks the command at the substitution' do
              expect(sut.call).to eq(['echo "', 'tee y', '"'])
            end
          end

          context 'when a substitution is inside single quotes' do
            let(:command) { "echo '$(tee y)'" }

            it 'keeps the command whole' do
              expect(sut.call).to eq(["echo '$(tee y)'"])
            end
          end

          context 'when a substitution is inside a parameter expansion' do
            let(:command) { 'echo ${x:-$(tee y)}' }

            it 'breaks the command at the substitution' do
              expect(sut.call).to eq(['echo $', 'x:-', 'tee y'])
            end
          end

          context 'when a parameter expansion is in braces' do
            let(:command) { 'echo ${HOME}' }

            it 'keeps the command whole' do
              expect(sut.call).to eq(['echo ${HOME}'])
            end
          end

          context 'when a backtick runs a command' do
            let(:command) { 'echo `tee y`' }

            it 'breaks the command at the backtick' do
              expect(sut.call).to eq(['echo ', 'tee y'])
            end
          end
        end
      end
    end
  end
end
