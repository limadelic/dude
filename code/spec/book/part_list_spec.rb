require_relative '../spec_helper'
require_relative '../../book/part_list'
require_relative '../../book/unit'

describe Book::PartList do
  let(:patterns) do
    [pattern('observer', 'Observer'), pattern('mediator', 'Mediator')]
  end
  let(:numbers) { { 'observer' => 8, 'mediator' => 12 } }
  let(:sut) { described_class.new(patterns, numbers) }
  let(:pages) { sut.pages }

  def pattern(id, name)
    Book::Unit.new(kind: 'pattern', id: id, name: name, left: true, pages: [])
  end

  it 'lists the patterns of the part with their page numbers and links' do
    expect(pages).to eq(
      [
        '<ul>' \
        '<li class="pattern"><a href="#observer">' \
        '<span class="name">Observer</span>' \
        '<span class="number">8</span></a></li>' \
        '<li class="pattern"><a href="#mediator">' \
        '<span class="name">Mediator</span>' \
        '<span class="number">12</span></a></li>' \
        '</ul>'
      ]
    )
  end

  context 'with more patterns than one page holds' do
    let(:patterns) do
      Array.new(19) { |i| pattern("p#{i}", "Pattern #{i}") }
    end

    it 'gives 18 lines to a page, each page with its own list' do
      expect(pages.map { |page| page.scan('<li ').size }).to eq([18, 1])
      expect(pages.map { |page| page.scan('<ul>').size }).to eq([1, 1])
    end
  end
end
