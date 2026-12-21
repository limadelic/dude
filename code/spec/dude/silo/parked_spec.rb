require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/parked'
require 'fileutils'
require 'tmpdir'

describe Dude::Silo::Parked do
  let(:sut) { described_class.new(path) }
  let(:home) { Dir.mktmpdir }
  let(:path) { File.join(home, '.claude', 'dude', 'off.json') }
  let(:fig) { { 'id' => 'f1', 'cwd' => '/fig' } }
  let(:oak) { { 'id' => 'o1', 'cwd' => '/oak' } }

  after { FileUtils.remove_entry(home) }

  it 'reads a missing file as empty' do
    expect(sut.read).to eq({})
  end

  it 'saves a row and reads it back' do
    sut.save('fig', 'f1', '/fig')

    expect(sut.read).to eq('fig' => fig)
  end

  it 'deletes only the named row' do
    sut.save('fig', 'f1', '/fig')
    sut.save('oak', 'o1', '/oak')
    sut.delete('fig')

    expect(sut.read).to eq('oak' => oak)
  end
end
