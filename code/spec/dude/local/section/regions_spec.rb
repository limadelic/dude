require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/section/regions'

module Dude
  module Local
    describe Section::Regions do
      let(:path) { '/fixture/home/.eli.yml' }
      let(:sut) { described_class.new(path) }
      let(:unreadable) { 'cannot read ~/.claude/.eli.yml' }
      let(:regions) { "global:\n  regions:\n    Delta:\n" }
      let(:broken) { "global: [\n" }
      let(:text) { "global: text\n" }
      let(:list) { "global:\n  regions: [Delta]\n" }
      let(:rows) { "- walter\n" }

      def list_of(yaml)
        stub(Files).found(path) { yaml }
        sut.list
      end

      def refused_file
        stub(Files).found(path) { raise Files::Refused }
        sut.list
      end

      it('lists the names') { expect(list_of(regions)).to eq %w[Delta] }
      it('is empty with no file') { expect(list_of(nil)).to eq [] }
      it('is empty with no global') { expect(list_of("a: 1\n")).to eq [] }
      it('refuses broken yaml') { expect_abort(unreadable) { list_of(broken) } }
      it('refuses text') { expect_abort(unreadable) { list_of(text) } }
      it('refuses a list') { expect_abort(unreadable) { list_of(list) } }
      it('refuses a top list') { expect_abort(unreadable) { list_of(rows) } }
      it('refuses unreadable') { expect_abort(unreadable) { refused_file } }
    end
  end
end
