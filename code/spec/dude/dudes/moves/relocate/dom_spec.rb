require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/relocate/dom'
require 'fileutils'
require 'tmpdir'

describe Dude::Dudes::Moves::Relocate::Dom do
  let(:home) { Dir.mktmpdir }
  let(:claude) { File.join(home, 'CLAUDE.md') }

  after do
    File.chmod(0o644, claude) if File.exist?(claude)
    FileUtils.remove_entry(home)
  end

  def move(name, old, new) = described_class.new(name, old, new, home).call

  def write(text) = File.write(claude, text)

  def read = File.read(claude)

  it 'gives the first line the new dom and keeps the rest' do
    write("You are otter, a solo of fig.\nkeep me\n")
    move('otter', 'fig', 'plum')
    expect(read).to eq("You are otter, a solo of plum.\nkeep me\n")
  end

  it 'adds the new dom to a dude with no dom' do
    write("You are otter.\n")
    move('otter', nil, 'plum')
    expect(read).to eq("You are otter, a solo of plum.\n")
  end

  it 'gives the new name and the new dom to the first line' do
    write("You are wren, a solo of fig.\n")
    move('wren', 'fig', 'plum')
    expect(read).to eq("You are wren, a solo of plum.\n")
  end

  it 'keeps a first line that is not the old dom and leaves the mtime' do
    write("You are otter, a fan of fig.\n")
    File.utime(Time.at(0), Time.at(0), claude)
    move('otter', 'fig', 'plum')
    expect(read).to eq("You are otter, a fan of fig.\n")
    expect(File.mtime(claude)).to eq(Time.at(0))
  end

  it 'keeps a first line of another name' do
    write("You are wren, a solo of fig.\n")
    move('otter', 'fig', 'plum')
    expect(read).to eq("You are wren, a solo of fig.\n")
  end

  it 'keeps the first line of a shared home when another dude moves' do
    write("You are otter, a solo of fig.\n")
    move('wren', 'fig', 'plum')
    expect(read).to eq("You are otter, a solo of fig.\n")
  end

  it 'keeps a first line with a space after the dom' do
    write("You are otter, a solo of fig. \n")
    move('otter', 'fig', 'plum')
    expect(read).to eq("You are otter, a solo of fig. \n")
  end

  it 'writes the form that dude new writes for a full name' do
    write("You are otter.fig, a solo of fig.\n")
    move('otter.fig', 'fig', 'plum')
    expect(read).to eq("You are otter.fig, a solo of plum.\n")
  end

  it 'does nothing and raises no error when there is no CLAUDE.md' do
    expect { move('otter', 'fig', 'plum') }.not_to raise_error
    expect(File.exist?(claude)).to be false
  end

  it 'does nothing and raises no error when there is no home' do
    expect do
      described_class.new('otter', 'fig', 'plum', nil).call
    end.not_to raise_error
  end

  it 'leaves a CLAUDE.md that cannot be read and raises no error' do
    write("You are otter, a solo of fig.\n")
    File.chmod(0o000, claude)
    expect { move('otter', 'fig', 'plum') }
      .to output("left: #{claude}\n").to_stdout
    File.chmod(0o644, claude)
    expect(read).to eq("You are otter, a solo of fig.\n")
  end

  it 'keeps the end of the file byte for byte' do
    write("You are otter, a solo of fig.\nno newline, é")
    move('otter', 'fig', 'plum')
    expect(read).to eq("You are otter, a solo of plum.\nno newline, é")
  end

  it 'takes the dom out of a dude that goes to no dom' do
    write("You are otter, a solo of fig.\n")
    move('otter', 'fig', nil)
    expect(read).to eq("You are otter.\n")
  end

  it 'takes the old dom and the home from the dude' do
    allow(Dude::Dudes::Moves::MvNames).to receive(:home_of).and_return(home)
    write("You are otter, a solo of fig.\n")
    described_class.move(Struct.new(:name, :dom).new('otter', 'fig'), 'plum')
    expect(read).to eq("You are otter, a solo of plum.\n")
  end

  it 'writes the first line that Home.files gives for each dom' do
    write(Dude::Dudes::Home.files('otter', 'fig')['CLAUDE.md'])
    move('otter', 'fig', 'plum')
    expect(read).to eq(Dude::Dudes::Home.files('otter', 'plum')['CLAUDE.md'])
  end
end
