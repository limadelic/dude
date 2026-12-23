require_relative '../spec_helper'
require_relative '../../book/cover'
require_relative '../../book/name'

describe Book::Cover do
  let(:name) { Book::Name.new("# The Dude’s Patterns\n\nfor Extreme Vibe Coding\n") }
  let(:sut) { described_class.new(name) }
  let(:front) { sut.front }
  let(:back) { sut.back }

  it 'is the cover page' do
    expect(front).to include('<section class="page cover" id="cover">')
  end

  it 'shows the title and the subtitle on the front' do
    expect(front).to include(
      '<h1>The Dude’s Patterns</h1>', '<p>for Extreme Vibe Coding</p>'
    )
  end

  it 'labels the picture on the front' do
    expect(front).to include('role="img"', 'aria-label="The Dude in gold"')
  end

  it 'is the back cover page' do
    expect(back).to include('<section class="page back" id="back">')
  end

  it 'says the book is alive and grows on the back' do
    expect(back).to include('🎳', 'The book is alive and grows.')
  end
end
