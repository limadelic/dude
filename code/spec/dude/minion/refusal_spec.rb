require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

module Dude
  class Minion
    describe Refusal do
      let(:work) { 'send the minion' }
      let(:ask) { 'send the minion, and ask for only what you need' }

      def reason(tool) = described_class.new(tool).reason

      def free?(tool) = described_class.new(tool).free?

      it('sends Bash') { expect(reason('Bash')).to eq work }
      it('sends Edit') { expect(reason('Edit')).to eq work }
      it('sends Write') { expect(reason('Write')).to eq work }
      it('sends NotebookEdit') { expect(reason('NotebookEdit')).to eq work }
      it('sends Grep') { expect(reason('Grep')).to eq work }
      it('sends Glob') { expect(reason('Glob')).to eq work }
      it('sends WebSearch') { expect(reason('WebSearch')).to eq work }
      it('sends WebFetch') { expect(reason('WebFetch')).to eq work }
      it('sends an MCP tool') { expect(reason('mcp__x__y')).to eq work }
      it('asks for less than Read') { expect(reason('Read')).to eq ask }
      it('allows SendMessage') { expect(reason('SendMessage')).to be_nil }
      it('allows Monitor') { expect(reason('Monitor')).to be_nil }
      it('allows no tool') { expect(reason(nil)).to be_nil }

      it('never stops SendMessage') { expect(free?('SendMessage')).to be true }

      it 'never stops StructuredOutput' do
        expect(free?('StructuredOutput')).to be true
      end

      it('can stop Bash') { expect(free?('Bash')).to be false }
    end
  end
end
