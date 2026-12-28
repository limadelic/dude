require_relative '../../spec_helper'
require_relative '../../../lib/dude/launch/boot'

describe Dude::Launch::Boot do
  include RR::DSL

  let(:shell) { Object.new }
  let(:encoding) { Object.new }
  let(:cli) { Object.new }
  let(:argv) { ['walter'] }
  let(:sut) { described_class.new(argv, shell: shell, encoding: encoding) }
  subject(:boot) { sut.run { cli } }

  context 'when the cli starts' do
    before do
      mock(encoding).default_external = Encoding::UTF_8
      mock(cli).start(['walter'])
      stub(shell).exit
    end

    it('sets the default external encoding to UTF-8') { boot }

    context 'when no exit is wanted' do
      before { dont_allow(shell).exit }

      it('does not exit with a status') { boot }
    end
  end

  context 'when the argv is not UTF-8' do
    let(:argv) { ['walter ⑂ fix'.b] }

    before do
      mock(encoding).default_external = Encoding::UTF_8
      mock(cli).start(['walter ⑂ fix'])
    end

    it('gives the words to the cli in UTF-8') { boot }
  end

  context 'when the argv is US-ASCII with UTF-8 bytes' do
    let(:argv) { ["walter \xE2\x91\x82 fix".force_encoding('US-ASCII')] }

    before do
      mock(encoding).default_external = Encoding::UTF_8
      mock(cli).start(['walter ⑂ fix'])
    end

    it('gives the words to the cli as valid UTF-8') { boot }
  end

  context 'when a word is frozen' do
    let(:argv) { ['walter'.freeze] }

    before do
      mock(encoding).default_external = Encoding::UTF_8
      mock(cli).start(['walter'])
    end

    it('gives the frozen word to the cli') { boot }
  end

  context 'when the start raises Interrupt' do
    before do
      mock(encoding).default_external = Encoding::UTF_8
      mock(cli).start(['walter']) { raise Interrupt }
      mock(shell).exit(130)
    end

    it('exits 130 when the start raises Interrupt') { boot }
  end

  context 'when the block raises Interrupt' do
    subject(:boot) { sut.run { raise Interrupt } }

    before do
      mock(encoding).default_external = Encoding::UTF_8
      mock(shell).exit(130)
    end

    it('exits 130 on Interrupt while loading') { boot }
  end

  context 'when the block raises LoadError' do
    subject(:boot) { sut.run { raise LoadError, 'x' } }

    before { mock(encoding).default_external = Encoding::UTF_8 }

    it('lets a LoadError out') { expect { boot }.to raise_error(LoadError) }
  end

  context 'when the start raises a Refusal' do
    before do
      mock(encoding).default_external = Encoding::UTF_8
      mock(cli).start(['walter']) { raise Dude::Refusal, 'name one' }
      mock(shell).abort('failed: name one')
    end

    it('aborts with the text of a Refusal') { boot }
  end

  context 'when the start raises Claude::Missing' do
    before do
      mock(encoding).default_external = Encoding::UTF_8
      mock(cli).start(['walter']) { raise Dude::Dudes::Claude::Missing }
      mock(shell).abort('failed: claude is not on PATH')
    end

    it('aborts with the text of Claude::Missing') { boot }
  end

  context 'with no encoding given' do
    let(:sut) { described_class.new(argv, shell: shell) }

    before do
      mock(Encoding).default_external = Encoding::UTF_8
      mock(cli).start(['walter'])
    end

    it('sets the encoding on Encoding') { boot }
  end

  context 'with no shell given' do
    let(:sut) { described_class.new(argv, encoding: encoding) }
    subject(:boot) { sut.run { raise Interrupt } }

    before do
      mock(encoding).default_external = Encoding::UTF_8
      mock(Kernel).exit(130)
    end

    it('exits 130 on Kernel') { boot }
  end
end
