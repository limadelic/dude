require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/rate_file'

module Dude
  module StatusLine
    class RateFile
      describe RateFile do
        let(:path) { PATH }
        let(:data) { { 'opus' => { 'input' => 5 } } }
        let(:read) { described_class.new.read }
        let(:default_path) do
          File.expand_path(
            '../../../lib/dude/status_line/price_rates.json', __dir__
          )
        end

        describe '#read' do
          before { mock(files).read(path) { '{"opus": {"input": 5}}' } }

          it('gives the rates of the file') { expect(read).to eq(data) }
        end

        describe 'the path' do
          it('points at price_rates.json') { expect(path).to eq(default_path) }
        end
      end
    end
  end
end
