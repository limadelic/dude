require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/mv_names'

describe Dude::Dudes::Moves::MvNames do
  include RR::DSL

  let(:files) { Object.new }
  let(:home) { '/h' }
  let(:md) { '/h/CLAUDE.md' }
  let(:local) { '/h/CLAUDE.local.md' }
  let(:left) { "left: #{md}" }
  let(:texts) { { md => "You are otter.\n", local => "# otter\n" } }
  let(:unreadable) { nil }
  let(:new_name) { 'wren' }
  let(:sut) { described_class.new(home, 'otter', new_name, files:) }
  let(:none) { described_class.new(nil, 'otter', 'wren', files:) }

  before do
    [md, local].each do |path|
      stub(files).exist?(path) { texts.key?(path) }
      stub(files).read(path, encoding: 'UTF-8') do
        raise Errno::EACCES, path if path == unreadable

        texts[path]
      end
    end
  end

  it('does nothing without a home') { expect(none.call).to eq nil }

  context 'with the old name on both files' do
    before do
      mock(files).write(md, "You are wren.\n")
      mock(files).write(local, "# wren\n")
    end

    it('gives the first line of each file the new name') { sut.call }
  end

  context 'with a first line that a person changed' do
    let(:texts) { { md => "You are otter, a fan.\n" } }

    before { dont_allow(files).write }

    it('keeps a first line that a person changed') { sut.call }
  end

  context 'with the old name further down' do
    let(:texts) { { local => "# otter\n\n## Locals\n\n- otter: x\n" } }

    before { mock(files).write(local, "# wren\n\n## Locals\n\n- otter: x\n") }

    it('keeps the old name further down') { sut.call }
  end

  context 'with no newline after the first line' do
    let(:texts) { { md => "You are otter.\nmore" } }

    before { mock(files).write(md, "You are wren.\nmore") }

    it('keeps the end of a file that has no newline') { sut.call }
  end

  context 'with a first line that has no newline' do
    let(:texts) { { md => 'You are otter.' } }

    before { dont_allow(files).write }

    it('keeps a first line with no newline') { sut.call }
  end

  context 'with no local file' do
    let(:texts) { { md => "You are otter.\n" } }

    before { mock(files).write(md, "You are wren.\n") }

    it('is no error when a file is missing') { sut.call }
  end

  context 'with a name that starts with the old name' do
    let(:texts) { { md => "You are otter2.\n", local => "# otter2\n" } }

    before { dont_allow(files).write }

    it('keeps a name that starts with the old name') { sut.call }
  end

  context 'with a dom in the first line' do
    let(:texts) { { md => "You are otter, a solo of fig.\n" } }

    before { mock(files).write(md, "You are wren, a solo of fig.\n") }

    it('keeps the dom of a dude in the first line') { sut.call }
  end

  context 'with a file it can not write' do
    before do
      mock(files).write(md, "You are wren.\n") { raise Errno::EACCES, md }
      mock(files).write(local, "# wren\n")
      mock(terminal).puts(left)
    end

    it('prints a file it can not write') { sut.call }
  end

  context 'with a file it can not read' do
    let(:unreadable) { md }

    before do
      mock(files).write(local, "# wren\n")
      mock(terminal).puts(left)
    end

    it('prints a file it can not read') { sut.call }
  end

  context 'with a file that is not UTF-8' do
    let(:texts) { { md => "You are otter.\n\xE9\n", local => "# otter\n" } }

    before do
      mock(files).write(local, "# wren\n")
      mock(terminal).puts(left)
    end

    it('keeps a file that is not UTF-8') { sut.call }
  end

  context 'with a name that is not ASCII' do
    let(:texts) { { md => "You are otter.\n" } }
    let(:new_name) { 'josé' }

    before { mock(files).write(md, "You are josé.\n") }

    it('reads and writes UTF-8') { sut.call }
  end

  context 'with the default files' do
    let(:sut) { described_class.new(home, 'otter', 'wren') }

    before do
      stub(Dude::Files).exist?(md) { true }
      stub(Dude::Files).exist?(local) { false }
      stub(Dude::Files).read(md, encoding: 'UTF-8') { "You are otter.\n" }
      mock(Dude::Files).write(md, "You are wren.\n")
    end

    it('uses the files of the disk by default') { sut.call }
  end
end
