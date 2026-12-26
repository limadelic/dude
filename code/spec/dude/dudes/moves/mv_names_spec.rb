require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/mv_names'

describe Dude::Dudes::Moves::MvNames do
  let(:home) { Dir.mktmpdir }

  def write(file, text) = File.write(File.join(home, file), text)

  def read(file) = File.read(File.join(home, file))

  def mv = described_class.new(home, 'otter', 'wren').call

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
    sut = described_class.new(nil, 'otter', 'wren')
    expect { sut.call }.not_to raise_error
  end

  it 'keeps a name that starts with the old name' do
    write('CLAUDE.md', "You are otter2.\n")
    write('CLAUDE.local.md', "# otter2\n")
    mv
    expect(read('CLAUDE.md')).to eq("You are otter2.\n")
    expect(read('CLAUDE.local.md')).to eq("# otter2\n")
  end

  it 'keeps the dom of a dude in the first line' do
    write('CLAUDE.md', "You are otter, a solo of fig.\n")
    mv
    expect(read('CLAUDE.md')).to eq("You are wren, a solo of fig.\n")
  end

  it 'prints a file it can not write and changes the other' do
    path = File.join(home, 'CLAUDE.md')
    write('CLAUDE.md', "You are otter.\n")
    write('CLAUDE.local.md', "# otter\n")
    File.chmod(0o444, path)
    expect { mv }.to output("left: #{path}\n").to_stdout
    expect(read('CLAUDE.local.md')).to eq("# wren\n")
  ensure
    File.chmod(0o644, path)
  end

  it 'prints a file it can not read and changes the other' do
    path = File.join(home, 'CLAUDE.md')
    write('CLAUDE.md', "You are otter.\n")
    write('CLAUDE.local.md', "# otter\n")
    File.chmod(0o000, path)
    expect { mv }.to output("left: #{path}\n").to_stdout
    File.chmod(0o644, path)
    expect(read('CLAUDE.md')).to eq("You are otter.\n")
    expect(read('CLAUDE.local.md')).to eq("# wren\n")
  ensure
    File.chmod(0o644, path)
  end

  it 'keeps a file that is not UTF-8 and changes the other' do
    path = File.join(home, 'CLAUDE.md')
    bytes = "You are otter.\n\xE9\n".b
    File.binwrite(path, bytes)
    write('CLAUDE.local.md', "# otter\n")
    expect { mv }.to output("left: #{path}\n").to_stdout
    expect(File.binread(path)).to eq(bytes)
    expect(read('CLAUDE.local.md')).to eq("# wren\n")
  end

  it 'reads and writes UTF-8 whatever the default encoding' do
    was = Encoding.default_external
    write('CLAUDE.md', "You are otter.\n")
    Encoding.default_external = 'US-ASCII'
    described_class.new(home, 'otter', 'josé').call
    expect(File.read(File.join(home, 'CLAUDE.md'), encoding: 'UTF-8'))
      .to eq("You are josé.\n")
  ensure
    Encoding.default_external = was
  end
end
