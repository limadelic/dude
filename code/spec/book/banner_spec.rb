require 'json'
require 'tempfile'
require_relative '../spec_helper'
require_relative '../../book/banner'

describe Book::Banner do
  let(:letters) do
    { 'A' => ['AA', 'A '], "'" => ['|', ' '], ' ' => ['  ', '  '] }
  end
  let(:file) { Tempfile.new.tap { |f| f.write(letters.to_json) && f.flush } }
  let(:sut) { described_class.new(file.path) }

  it 'draws each letter of the title side by side' do
    expect(sut.of('Aa')).to eq("AAAA\nA A")
  end

  it 'draws the curly apostrophe and the space' do
    expect(sut.of('a’ a')).to eq("AA|  AA\nA    A")
  end

  it 'starts a new row when the next word does not fit' do
    expect(sut.of('aaaaaa aaaaaa').lines.size).to eq(4)
  end

  it 'leaves out a letter that it cannot draw' do
    expect(sut.of('a€')).to eq("AA\nA")
  end
end
