require 'dude/guide/clean'

RSpec.describe 'a book with both kinds of contents rows' do
  let(:book) do
    '<section class="page contents"><ul>' \
      '<li class="pattern" data-id="the_human">' \
      '<span class="name">The human</span></li>' \
      '<li class="pattern"><a href="#extreme">Extreme</a></li>' \
      '<li class="pattern" data-run="x"><span class="name">Bad</span></li>' \
      '</ul></section>'
  end

  it 'keeps the data-id row and the link row, and cuts the other data' do
    expect(Dude::Guide::Clean.new(book, []).html).to eq(
      '<section class="page contents"><ul>' \
        '<li class="pattern" data-id="the_human">' \
        '<span class="name">The human</span></li>' \
        '<li class="pattern"><a href="#extreme">Extreme</a></li>' \
        '<li class="pattern"><span class="name">Bad</span></li>' \
        '</ul></section>'
    )
  end
end
