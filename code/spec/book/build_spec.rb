require_relative '../spec_helper'
require_relative '../helpers/book_docs'
require_relative '../../book/build'
require 'tmpdir'

describe Book::Build do
  let(:sut) do
    described_class.new(docs: docs, output: output, edition: edition)
  end
  let(:docs) { BookDocs.write(Dir.mktmpdir('docs')) }
  let(:output) { File.join(Dir.mktmpdir('site'), 'site', 'index.html') }
  let(:edition) { '2026-12-22' }
  let(:html) { File.read(output) }
  let(:sections) do
    html.scan(%r{<section class="([^"]+)" id="([^"]+)">(.*?)</section>}m)
  end
  let(:ids) { sections.map { |_, id| id } }
  let(:classes) { sections.to_h { |klass, id, _| [id, klass] } }
  let(:numbers) { sections.to_h { |_, id, body| [id, number_of(body)] } }
  let(:book_order) do
    %w[
      cover title preface preface_2 orders orders_blank observer
      observer_2 flow flow_blank mediator back
    ]
  end
  let(:expected_numbers) do
    {
      'title' => 1,
      'preface' => 2,
      'preface_2' => 3,
      'orders' => 4,
      'observer' => 6,
      'observer_2' => 7,
      'flow' => 8,
      'mediator' => 10
    }
  end

  before { sut.call }

  def number_of(body)
    body[%r{<footer>(\d+)</footer>}, 1]&.to_i
  end

  it 'writes the page to the output path' do
    expect(File.exist?(output)).to be true
  end

  it 'lists the pages in book order' do
    expect(ids).to eq(book_order)
  end

  it 'numbers the pages from the title page' do
    expect(numbers.compact).to eq(expected_numbers)
  end

  it 'starts each part and pattern on a left page' do
    expect(classes.values_at('orders', 'observer', 'flow', 'mediator')).to(
      all(include('left'))
    )
  end

  it 'adds a blank right page where a part or pattern needs a left page' do
    expect(classes.values_at('orders_blank', 'flow_blank')).to eq(
      ['page right blank', 'page right blank']
    )
  end

  it 'puts the edition on the title page' do
    expect(html).to include('Edition 2026-12-22')
  end

  it 'keeps [[Links]] as written' do
    expect(html).to include('[[Mediator]]')
  end

  it 'inlines the book css and js in the template' do
    expect(html).to include('p { color: red }', 'var book = 1;')
  end
end
