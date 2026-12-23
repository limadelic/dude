require_relative '../spec_helper'
require_relative '../../book/cover'
require_relative '../../book/name'

describe Book::Cover do
  let(:name) do
    Book::Name.new(
      "# The Dude’s Patterns\n\nfor Extreme Vibe Coding\n\nby: the human\n"
    )
  end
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

  it 'shows the byline on the front only' do
    expect(front).to include('<p class="by">by: the human</p>')
    expect(back).not_to include('by: the human')
  end

  it 'puts the author picture beside the byline text' do
    portrait = 'data:image/webp;base64,AAAA'
    html = described_class.new(name, portrait).front
    expect(html).to include(
      '<div class="byline"><span class="coin">' \
      '<img src="data:image/webp;base64,AAAA" alt="the human"></span>' \
      '<p class="by">by: the human</p></div>'
    )
  end

  it 'shows only the byline text when there is no author picture' do
    expect(front).to include(
      '<div class="byline"><p class="by">by: the human</p></div>'
    )
    expect(front).not_to include('<img')
  end

  it 'labels the picture on the front' do
    expect(front).to include('role="img"', 'aria-label="The Dude in gold"')
  end

  it 'draws the frame as two rules on the front and the back' do
    rules = [
      '<div class="rule r1" aria-hidden="true"></div>',
      '<div class="rule r2" aria-hidden="true"></div>'
    ]
    expect(front).to include(*rules)
    expect(back).to include(*rules)
  end

  it 'defines the gold once and strokes the corner ornaments with it' do
    expect(front.scan('id="gold"').size).to eq(1)
    expect(front).to include('stroke="url(#gold)"', 'fill="url(#gold)"')
    expect(front).not_to include('currentColor')
  end

  it 'is the back cover page' do
    expect(back).to include('<section class="page back" id="back">')
  end

  it 'says the book is alive and grows on the back' do
    expect(back).to include('🎳', 'The book is alive and grows.')
  end

  it 'puts a prompt with a cursor under the subtitle and on the back' do
    prompt = '<p class="prompt">$ ' \
             '<span class="cursor" aria-hidden="true"></span></p>'
    expect(front).to include(prompt)
    expect(back).to include(prompt)
  end

  it 'puts the matrix author square beside the byline text' do
    html = described_class.new(name, 'AAAA', 'BBBB').front
    expect(html).to include(
      '<div class="byline"><span class="coin">' \
      '<img src="AAAA" alt="the human"></span>' \
      '<span class="square"><img src="BBBB" alt="the human"></span>' \
      '<p class="by">by: the human</p></div>'
    )
  end

  it 'shows no matrix square when there is no matrix author picture' do
    expect(front).not_to include('class="square"')
  end
end
