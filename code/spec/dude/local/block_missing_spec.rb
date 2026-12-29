require_relative '../../spec_helper'
require 'dude/local/block'

module Dude
  module Local
    describe Block, '.missing' do
      let(:row) { 'No local for pimp: ask dude to add your row.' }

      let(:made) { described_class.missing('pimp') }

      it('asks the dude to add the row') { expect(made).to eq(row) }
    end
  end
end
