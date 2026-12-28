require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/book_shell'

describe Dude::Helpers::BookShell, '.print_table' do
  include RR::DSL

  let(:shell) { Object.new }
  let(:sut) { described_class.new(shell) }
  let(:opts) { { indent: 2, truncate: false } }
  let(:ls_row) { ['dude ls', '# List your dudes'] }
  let(:doms_row) { ['dude doms', '# List doms: emoji, name, row count'] }
  let(:list) { [doms_row, ls_row] }

  before do
    stub(shell).print_table
    stub(shell).say
    stub(Dude::Grammar::SentenceHelp).book_rows { [ls_row] }
  end

  describe 'the book rows' do
    before { mock(shell).print_table([ls_row], **opts) }

    it('prints the book rows first') { sut.print_table(list, **opts) }
  end

  describe 'the more line' do
    before { mock(shell).say("\nMore:") }

    it('says More after an empty line') { sut.print_table(list, **opts) }
  end

  describe 'the rest' do
    before { mock(shell).print_table([doms_row], **opts) }

    it('prints the rest of the rows') { sut.print_table(list, **opts) }
  end
end
