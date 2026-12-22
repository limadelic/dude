require_relative '../spec_helper'
require_relative '../../book/cover'

describe Book::Cover do
  let(:sut) { described_class.new }
  let(:front) { sut.front }
  let(:back) { sut.back }

  it 'is the cover page' do
    expect(front).to include('<section class="page cover" id="cover">')
  end

  it 'shows the title, the tagline and the ball on the front' do
    expect(front).to include(
      'Patterns', 'that evolve agents', '🎳', 'a living book'
    )
  end

  it 'is the back cover page' do
    expect(back).to include('<section class="page back" id="back">')
  end

  it 'says the book is alive and grows on the back' do
    expect(back).to include('🎳', 'The book is alive and grows.')
  end
end
