require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/section/append'

module Dude
  module Local
    describe Section::Append do
      let(:lines) do
        ["# Alpha\n", "\n", "- one\n", "\n", "# Gamma\n", "\n", "- four\n"]
      end
      let(:row) { "- five\n" }
      let(:sut) { described_class.new(lines, %w[Alpha Delta Gamma]) }
      let(:block) { ["# Delta\n", "\n", row, "\n"] }
      let(:top) { ["# Delta\n", "\n", row] }
      let(:below) { described_class.new(lines, %w[Delta Alpha]) }
      let(:above) { below.call('delta', row)[0, 3] }
      let(:made_end) do
        described_class.new(['- x'], %w[Delta]).call('delta', row)
      end
      let(:expected_end) { ["- x\n", "\n", *top] }
      let(:neither) do
        'no section named x, name it first in ~/.claude/.eli.yml'
      end
      let(:two) do
        'more than one section named a: Alpha, Gamma'
      end

      def call(name) = sut.call(name, row)

      def add(name, row)
        lines = ["# Beta\n", "\n", "- two"]
        described_class.new(lines, %w[Beta Gamma]).call(name, row).join
      end

      it('adds after the last item') { expect(call('alpha')[3]).to eq row }
      it('finds part of a title') { expect(call('gam')[7]).to eq row }
      it('makes a region') { expect(call('delta')[4, 4]).to eq block }
      it('makes a region above') { expect(above).to eq top }
      it('makes a region at end') { expect(made_end).to eq expected_end }
      it('refuses the unknown') { expect_abort(neither) { call('x') } }
      it('refuses two titles') { expect_abort(two) { call('a') } }
      it('adds') { expect(add('beta', row)).to end_with("- two\n- five\n") }
      it('gaps') { expect(add('gamma', row)).to include("- two\n\n# Gamma") }
    end
  end
end
