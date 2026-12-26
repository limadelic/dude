require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/notes/local_named'

describe Dude::Helpers::Notes::LocalNamed do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[@ lark local] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:document) { Object.new }
  let(:path) { '/fig/lark/CLAUDE.local.md' }

  before do
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).dude_names { ['lark'] }
    stub(Dude::Local::Resolver).path_of('lark') { path }
  end

  describe '#call' do
    it 'prints the whole local of the named dude' do
      stub(Dude::Texts::Document).new(path, anything, anything) { document }
      mock(document).run([])

      sut.call
    end

    it 'says where the local is when the dude has none' do
      stub(File).file?(path) { false }

      expect_abort("no local at /fig/lark/CLAUDE.local.md\n") { sut.call }
    end
  end
end
