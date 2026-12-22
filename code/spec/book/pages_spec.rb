require_relative '../spec_helper'
require_relative '../../book/pages'

describe Book::Pages do
  let(:sut) { described_class }
  let(:text) { "# One\n\nFirst.\n\n---\n\n## Two\n\nSecond." }

  it 'makes a page at each --- line' do
    expect(sut.from(text).size).to eq(2)
  end

  it 'renders markdown as html' do
    expect(sut.from(text).first).to include('<h1>One</h1>')
  end

  it 'adds no ids to headings, so section ids stay unique' do
    expect(sut.from(text).first).not_to include('id=')
  end

  it 'renders a ~~~ sketch as a code block' do
    expect(sut.from("~~~\nA\n~~~").first).to include('<pre><code>')
  end

  it 'keeps [[Links]] as text' do
    expect(sut.from('See [[Mediator]].').first).to include('[[Mediator]]')
  end
end
