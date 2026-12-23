require_relative '../spec_helper'
require_relative '../../book/section'

describe Book::Section do
  let(:sut) do
    described_class.new(
      number: number, id: 'observer', kind: 'pattern', body: body
    )
  end
  let(:number) { 3 }
  let(:body) { '<h1>x</h1>' }

  it 'puts an odd page on the right with its number' do
    expect(sut.to_s).to eq(
      '<section class="page right pattern" id="observer">' \
      '<div class="text"><h1>x</h1></div><footer>3</footer></section>'
    )
  end

  context 'when the page is even' do
    let(:number) { 4 }

    it 'puts it on the left' do
      expect(sut.to_s).to include('class="page left pattern"')
    end
  end

  context 'when the page is blank' do
    let(:sut) do
      described_class.new(number: 5, id: 'orders_blank', kind: 'blank')
    end

    it 'renders an empty right page' do
      expect(sut.to_s).to eq(
        '<section class="page right blank" id="orders_blank"></section>'
      )
    end
  end
end
