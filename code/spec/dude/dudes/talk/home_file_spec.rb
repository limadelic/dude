require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/talk/home_file'

describe Dude::Dudes::Talk::HomeFile do
  include RR::DSL

  let(:home) { '/h/fig' }
  let(:path) { "#{home}/CLAUDE.md" }
  let(:registry) { '/h/roster.json' }
  let(:files) { Object.new }
  let(:rows) do
    { 'ann' => { 'home' => '/h/ann' }, 'fig' => { 'home' => home } }
  end
  let(:roster) { JSON.generate('silos' => rows) }
  let(:text) { "You are fig.\n" }
  let(:exists) { true }
  let(:label) { "Your CLAUDE.md: #{path}" }
  let(:shown) { "#{label}\n#{text}" }
  let(:pointer) { "Read #{path} now, all of it, before you do anything else." }
  let(:stranger) do
    "not a dude of this machine: #{home}; " \
      'open claude there and answer the trust prompt'
  end
  let(:sut) { described_class.new(path, registry, files:) }

  before do
    stub(files).exist?(path) { exists }
    stub(files).size(path) { text.bytesize }
    stub(files).read(path) { text }
    stub(files).read(registry, encoding: Encoding::UTF_8) { roster }
  end

  def prints(out) = expect { sut.call }.to output(out).to_stdout

  context 'when the folder is the home of a roster row' do
    it('prints the path line, then the file') { prints(shown) }

    context 'when the home of the row ends in a slash' do
      let(:rows) { { 'fig' => { 'home' => "#{home}/" } } }

      it('prints the path line, then the file') { prints(shown) }
    end

    context 'when the path has a dot folder' do
      let(:sut) do
        described_class.new("#{home}/./CLAUDE.md", registry, files:)
      end

      it('prints the path line, then the file') { prints(shown) }
    end

    context 'when the file is over 10000 bytes' do
      let(:text) { 'x' * 10_001 }
      let(:shown) { "#{label}\n#{pointer}\n" }

      it('prints the path line, then a pointer') { prints(shown) }
    end

    context 'when the file is exactly 10000 bytes' do
      let(:text) { 'x' * 10_000 }
      let(:shown) { "#{label}\n#{text}\n" }

      it('prints the path line, then the whole file') { prints(shown) }
    end

    context 'when the file is the local of the dude' do
      let(:path) { "#{home}/CLAUDE.local.md" }
      let(:text) { "# fig\n" }
      let(:label) do
        "Your local: #{path}. Your riley, todos and rules go in it, " \
          'and in no other CLAUDE.local.md.'
      end

      it('prints the local line with its rule, then the file') { prints(shown) }
    end

    context 'with the default registry' do
      let(:sut) { described_class.new(path, files:) }

      before { mock(Dude::Transcript::DudeRegistry).path { registry } }

      it('reads the roster of the registry') { prints(shown) }
    end
  end

  context 'when a fork row has no home and comes first' do
    let(:fork) { { 'fork' => 'w' } }
    let(:rows) { { 'fig ⑂ w' => fork, 'fig' => { 'home' => home } } }

    it('prints the path line, then the file') { prints(shown) }
  end

  context 'when the folder is not the home of any row' do
    let(:rows) do
      { 'ann' => { 'home' => '/h/ann' }, 'fig' => { 'home' => '/h/other' } }
    end

    it('prints the stranger line, not the file') { prints("#{stranger}\n") }
  end

  context 'when the roster has the dudes key' do
    let(:roster) { JSON.generate('dudes' => rows) }

    it('prints the path line, then the file') { prints(shown) }
  end

  context 'when the roster has no dudes' do
    let(:roster) { '{}' }

    it('prints the stranger line') { prints("#{stranger}\n") }
  end

  context 'when the roster is missing' do
    let(:roster) { raise Errno::ENOENT }

    it('prints the stranger line') { prints("#{stranger}\n") }
  end

  context 'when the file is missing' do
    let(:exists) { false }

    it('prints nothing') { prints('') }
  end

  context 'with the default files' do
    let(:sut) { described_class.new(path, registry) }

    before { mock(File).exist?(path) { false } }

    it('prints nothing') { prints('') }
  end
end
