require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/notes/local_named'

describe Dude::Helpers::Notes::LocalNamed do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[@ ox local] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:document) { Object.new }
  let(:path) { '/fig/ox/CLAUDE.local.md' }
  let(:missing) { 'failed: no local at /fig/ox/CLAUDE.local.md' }

  before do
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).dude_names { ['ox'] }
    stub(Dude::Local::Resolver).path_of('ox') { path }
  end

  describe '#call' do
    context 'when the local is there' do
      before do
        mock(Dude::Texts::Document).new(path, missing, missing) { document }
        mock(document).run([])
      end

      it 'runs the document of the local for the whole text' do
        sut.call
      end
    end

    context 'when two dudes have names' do
      let(:second) { Object.new }
      let(:texts) { Dude::Texts::Document }
      let(:fig_path) { '/fig/fig/CLAUDE.local.md' }
      let(:fig_missing) { 'failed: no local at /fig/fig/CLAUDE.local.md' }

      before do
        stub(selection).dude_names { %w[ox fig] }
        stub(Dude::Local::Resolver).path_of('fig') { fig_path }
        mock(texts).new(path, missing, missing) { document }.ordered
        mock(document).run([]).ordered
        mock(texts).new(fig_path, fig_missing, fig_missing) { second }.ordered
        mock(second).run([]).ordered
      end

      it 'runs the document of each local in the order of the names' do
        sut.call
      end
    end

    context 'when the local file is missing' do
      before { stub(File).file?(path) { false } }

      it 'aborts with where the local should be' do
        expect_abort("#{missing}\n") { sut.call }
      end
    end

    context 'when the local file cannot be read' do
      before do
        stub(File).file?(path) { true }
        stub(File).binread(path) { raise Errno::EACCES }
      end

      it 'aborts with the same words when unreadable' do
        expect_abort("#{missing}\n") { sut.call }
      end
    end

    context 'when the local is under the home folder' do
      before do
        stub(Dir).home { '/fig' }
        stub(File).file?(path) { false }
      end

      it 'shows the path of the missing local with a tilde' do
        expect_abort("failed: no local at ~/ox/CLAUDE.local.md\n") { sut.call }
      end
    end
  end
end
