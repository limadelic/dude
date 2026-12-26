require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/mv_names'

describe Dude::Dudes::MvNames do
  let(:home) { Dir.mktmpdir }

  def write(file, text) = File.write(File.join(home, file), text)

  def read(file) = File.read(File.join(home, file))

  def mv(dom = nil) = described_class.new(home, 'otter', 'wren', dom).call

  it 'gives the first line of each file the new name' do
    write('CLAUDE.md', "You are otter.\n")
    write('CLAUDE.local.md', "# otter\n")
    mv
    expect(read('CLAUDE.md')).to eq("You are wren.\n")
    expect(read('CLAUDE.local.md')).to eq("# wren\n")
  end

  it 'keeps a first line that a person changed' do
    write('CLAUDE.md', "You are otter, a fan.\n")
    mv
    expect(read('CLAUDE.md')).to eq("You are otter, a fan.\n")
  end

  it 'keeps the old name further down' do
    write('CLAUDE.local.md', "# otter\n\n## Locals\n\n- otter: x\n")
    mv
    expect(read('CLAUDE.local.md')).to eq("# wren\n\n## Locals\n\n- otter: x\n")
  end

  it 'keeps the end of a file that has no newline' do
    write('CLAUDE.md', "You are otter.\nmore")
    mv
    expect(read('CLAUDE.md')).to eq("You are wren.\nmore")
  end

  it 'keeps a first line with no newline' do
    write('CLAUDE.md', 'You are otter.')
    mv
    expect(read('CLAUDE.md')).to eq('You are otter.')
  end

  it 'is no error when a file is missing' do
    write('CLAUDE.md', "You are otter.\n")
    mv
    expect(File.exist?(File.join(home, 'CLAUDE.local.md'))).to be(false)
    expect(read('CLAUDE.md')).to eq("You are wren.\n")
  end

  it 'is no error without a home' do
    sut = described_class.new(nil, 'otter', 'wren', nil)
    expect { sut.call }.not_to raise_error
  end

  it 'keeps a name that starts with the old name' do
    write('CLAUDE.md', "You are otter2.\n")
    write('CLAUDE.local.md', "# otter2\n")
    mv
    expect(read('CLAUDE.md')).to eq("You are otter2.\n")
    expect(read('CLAUDE.local.md')).to eq("# otter2\n")
  end

  it 'gives a dude in a dom the words of its dom' do
    write('CLAUDE.md', "You are otter, a solo of fig.\n")
    mv('fig')
    expect(read('CLAUDE.md')).to eq("You are wren, a solo of fig.\n")
  end
end
