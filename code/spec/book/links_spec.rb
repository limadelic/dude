require_relative '../spec_helper'
require_relative '../../book/links'

describe Book::Links do
  let(:sut) { described_class.new('Mediator' => 'mediator') }

  it 'makes [[Name]] a link to its pattern, with the name as text' do
    expect(sut.apply('See [[Mediator]].', 'x.md')).to eq(
      'See <a href="#mediator">Mediator</a>.'
    )
  end

  it 'leaves the text of a ~~~ block as it is, and links the rest' do
    text = "~~~\nA [[Mediator]]\n~~~\n[[Mediator]]"
    expect(sut.apply(text, 'x.md')).to eq(
      "~~~\nA [[Mediator]]\n~~~\n<a href=\"#mediator\">Mediator</a>"
    )
  end

  it 'leaves the text of a ``` block as it is, and links the rest' do
    text = "```\nA [[Mediator]]\n```\n[[Mediator]]"
    expect(sut.apply(text, 'x.md')).to eq(
      "```\nA [[Mediator]]\n```\n<a href=\"#mediator\">Mediator</a>"
    )
  end

  it 'escapes the name it links, once' do
    sut = described_class.new("Map's & <Fire>" => 'maps')
    expect(sut.apply("[[Map's & <Fire>]]", 'x.md')).to eq(
      '<a href="#maps">Map&#39;s &amp; &lt;Fire&gt;</a>'
    )
  end

  it 'stops with the name and the file when no pattern has it' do
    expect { sut.apply('See [[Nope]].', 'docs/x.md') }.to raise_error(
      'unknown pattern [[Nope]] in docs/x.md'
    )
  end
end
