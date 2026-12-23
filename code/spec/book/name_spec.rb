require_relative '../spec_helper'
require_relative '../../book/name'

describe Book::Name do
  let(:sut) do
    described_class.new("# The Dude’s Guide\n\nto Extreme Vibe Coding\n")
  end

  it 'takes the title from the first line' do
    expect(sut.title).to eq('The Dude’s Guide')
  end

  it 'takes the subtitle from the second line' do
    expect(sut.subtitle).to eq('to Extreme Vibe Coding')
  end

  it 'takes the byline from the third line' do
    name = described_class.new("# Title\n\nsub\n\nby: the human\n")
    expect([name.subtitle, name.by]).to eq(['sub', 'by: the human'])
  end

  it 'joins the title and the subtitle to the full name' do
    expect(sut.full).to eq('The Dude’s Guide to Extreme Vibe Coding')
  end

  it 'escapes the title and the subtitle for html' do
    name = described_class.new("# Tom & <Jerry>\n\nfor \"Tests\"\n")
    expect([name.title, name.subtitle]).to eq(
      ['Tom &amp; &lt;Jerry&gt;', 'for &quot;Tests&quot;']
    )
  end
end
