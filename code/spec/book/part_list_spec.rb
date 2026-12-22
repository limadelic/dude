require_relative '../spec_helper'
require_relative '../../book/part_list'
require_relative '../../book/unit'

describe Book::PartList do
  let(:patterns) do
    [pattern('observer', 'Observer'), pattern('mediator', 'Mediator')]
  end
  let(:numbers) { { 'observer' => 8, 'mediator' => 12 } }
  let(:sut) { described_class.new(patterns, numbers) }

  def pattern(id, name)
    Book::Unit.new(kind: 'pattern', id: id, name: name, left: true, pages: [])
  end

  it 'lists the patterns of the part with their page numbers and links' do
    expect(sut.html).to eq(
      '<ul>' \
      '<li class="pattern"><a href="#observer">' \
      '<span class="name">Observer</span>' \
      '<span class="number">8</span></a></li>' \
      '<li class="pattern"><a href="#mediator">' \
      '<span class="name">Mediator</span>' \
      '<span class="number">12</span></a></li>' \
      '</ul>'
    )
  end
end
