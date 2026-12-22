require_relative '../spec_helper'
require_relative '../../book/title'

describe Book::Title do
  let(:sut) { described_class.new('2026-12-22') }
  let(:unit) { sut.unit }
  let(:html) { unit.pages.first }

  it 'names the page title' do
    expect(unit.id).to eq('title')
  end

  it 'makes the title page a right page' do
    expect(unit.left).to be false
  end

  it 'puts the name, the tagline and the edition on the title page' do
    expect(html).to include(
      'Patterns that evolve agents', 'a living book', 'Edition 2026-12-22'
    )
  end
end
