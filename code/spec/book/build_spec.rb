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
  let(:matrix_css) do
    File.read(File.expand_path('../../../docs/theme/matrix.css', __dir__))
  end
  let(:sections) do
    html.scan(%r{<section class="([^"]+)" id="([^"]+)">(.*?)</section>}m)
  end
  let(:ids) { sections.map { |_, id| id } }
  let(:classes) { sections.to_h { |klass, id, _| [id, klass] } }
  let(:numbers) { sections.to_h { |_, id, body| [id, number_of(body)] } }
  let(:book_order) do
    %w[
      cover title preface preface_2 contents contents_blank orders orders_2
      observer observer_2 flow flow_2 mediator map glossary index back
    ]
  end
  let(:expected_numbers) do
    {
      'title' => 1, 'preface' => 2, 'preface_2' => 3, 'contents' => 4,
      'orders' => 6, 'orders_2' => 7, 'observer' => 8, 'observer_2' => 9,
      'flow' => 10, 'flow_2' => 11, 'mediator' => 12,
      'map' => 13, 'glossary' => 14, 'index' => 15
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

  it 'adds a blank right page where the contents leave a part on the right' do
    expect(classes.values_at('contents_blank')).to eq(['page right blank'])
  end

  it 'puts the edition on the title page' do
    expect(html).to include('Edition 2026-12-22')
  end

  it 'inlines the cover css with the picture as a data uri' do
    expect(html).to include(
      '.cover { color: red; background: url(data:image/webp;base64,' \
      "#{['webp bytes'].pack('m0')}) }"
    )
    expect(html).not_to include('cover.webp')
  end

  context 'when title.md has another title' do
    before do
      BookDocs.write_file(
        File.join(docs, 'title.md'), "# Tom & <Jerry>\n\nfor Tests\n"
      )
      sut.call
    end

    it 'shows the escaped title on the html title, cover and title page' do
      name = 'Tom &amp; &lt;Jerry&gt;'
      expect(html).to include(
        "<title>#{name} for Tests</title>", "<h1>#{name}</h1>",
        "<h1>#{name} for Tests</h1>"
      )
    end
  end

  it 'turns [[Links]] into links to their patterns' do
    expect(html).to include('<a href="#mediator">Mediator</a>')
    expect(html).not_to include('[[Mediator]]')
  end

  it 'lists each part and pattern on the contents page with its number' do
    expect(html).to include(
      '<a href="#mediator"><span class="name">Mediator</span>' \
      '<span class="number">12</span></a>'
    )
  end

  it 'lists the map, glossary and index on the contents page' do
    expect(html).to include(
      '<a href="#index"><span class="name">Index</span>' \
      '<span class="number">15</span></a>'
    )
  end

  it 'inlines the book css and js in the template' do
    expect(html).to include('p { color: red }', 'var book = 1;')
  end

  it 'puts the drawer css and js after the book css and js' do
    expect(html).to include(
      '#drawer[hidden] { display: none }', 'var drawer = 1;'
    )
    expect(html.index('p { color: red }')).to be < html.index('#drawer[hidden]')
    expect(html.index('var book = 1;')).to be < html.index('var drawer = 1;')
  end

  it 'puts every pattern line of the contents page in the drawer' do
    drawer = html[%r{<aside.*</aside>}m]
    contents = html[%r{<section class="[^"]*" id="contents">.*?</section>}m]
    expect(drawer).to include(*contents.scan(/<li class="pattern".*?<\/li>/))
  end

  it 'puts the theme switch between the book and the drawer' do
    nav = html.index('<nav class="themes"')
    expect(html.index('</main>')).to be < nav
    expect(nav).to be < html.index('<aside id="drawer"')
  end

  it 'inlines the matrix css after the drawer css, and the theme js' do
    expect(html).to include('p { color: green }', 'var theme = 1;')
    matrix = html.index('p { color: green }')
    expect(html.index('#drawer[hidden]')).to be < matrix
  end

  it 'reads the saved theme before the first paint' do
    file = File.expand_path('../../../docs/theme/template.html.erb', __dir__)
    template = File.read(file)
    read = template.index("getItem('book_theme')")
    expect(read).to be < template.index('<style>')
  end

  it 'puts the icon in the page, so the browser asks for no file' do
    file = File.expand_path('../../../docs/theme/template.html.erb', __dir__)
    BookDocs.write_file(File.join(docs, 'theme', 'icon.png'), 'dude')
    FileUtils.cp(file, File.join(docs, 'theme', 'template.html.erb'))
    sut.call
    expect(html).to include('href="data:image/png;base64,ZHVkZQ=="')
  end

  it 'keeps matrix on the screen, so print stays classic' do
    expect(matrix_css).to start_with(
      "#shell {\n  display: none;\n}\n\n@media screen {"
    )
  end

  it 'puts the matrix pictures in the shell and not on the cover' do
    BookDocs.write_file(File.join(docs, 'theme', 'cover_matrix.webp'), 'dude')
    BookDocs.write_file(File.join(docs, 'theme', 'author_matrix.webp'), 'face')
    sut.call
    page = File.read(output)
    pictures = %w[dude face].map { |bytes| [bytes].pack('m0') }
    expect(page[%r{<section id="shell".*?</section>}m]).to include(*pictures)
    expect(page[%r{<main.*</main>}m]).not_to include(*pictures)
  end

  it 'puts the moving dude in the switch one time' do
    BookDocs.write_file(File.join(docs, 'theme', 'switch.webp'), 'moves')
    BookDocs.write_file(
      File.join(docs, 'theme', 'book.css'), 'a { background: url(switch.webp) }'
    )
    sut.call
    expect(File.read(output).scan(['moves'].pack('m0')).size).to eq(1)
  end

  it 'puts the shell between the book and the theme switch' do
    shell = html.index('<section id="shell"')
    expect(html.index('</main>')).to be < shell
    expect(shell).to be < html.index('<nav class="themes"')
  end

  it 'inlines the shell js before the theme js' do
    expect(html.index('var shell = 1;')).to be < html.index('var theme = 1;')
  end

  it 'makes one full picture the cover when its file is there' do
    BookDocs.write_file(File.join(docs, 'theme', 'cover_face.webp'), 'face')
    sut.call
    expect(File.read(output)).to include(
      ".face { background: url(data:image/webp;base64,#{['face'].pack('m0')}) }"
    )
  end

  it 'leaves the full picture rules out when its file is absent' do
    expect(html).not_to include('.face {')
  end

  it 'inlines the author picture on the cover when its file is there' do
    BookDocs.write_file(File.join(docs, 'theme', 'author_classic.webp'), 'webp')
    sut.call
    expect(File.read(output)).to include(
      '<img src="data:image/webp;base64,', 'alt="the human"'
    )
  end

  it 'gives no id two times and no link to a missing id' do
    ids = html.scan(/ id="([^"]+)"/).flatten
    expect(ids).to eq(ids.uniq)
    expect(html.scan(/href="#([^"]+)"/).flatten - ids).to eq([])
  end

  context 'when the contents have more than one page' do
    before do
      20.times do |i|
        file = format('%02d_extra%d.md', i + 10, i)
        BookDocs.write_file(
          File.join(docs, 'parts', '02_flow', file),
          "# Extra #{i}\n\nOne more.\n"
        )
      end
      sut.call
    end

    it 'has a second contents page' do
      expect(ids).to include('contents_2')
    end

    it 'gives each contents line the page number of its page' do
      contents = html.scan(/<section class="[^"]*" id="contents.*?<\/section>/m)
      lines = contents.join.scan(/href="#([^"]+)".*?class="number">(\d+)</)
      expect(lines.size).to be > 20
      expect(lines).to all(satisfy { |id, number| numbers[id] == number.to_i })
    end

    it 'starts each part and pattern on a left page' do
      firsts = classes.select do |id, klass|
        %w[part pattern].include?(klass.split.last) && !id.match?(/_\d+\z/)
      end
      expect(firsts.size).to be > 20
      expect(firsts.values).to all(include('left'))
    end
  end

  context 'when the glossary has more than one page' do
    let(:term_pages) do
      sections.flat_map do |_, _, body|
        body.scan(/<dt id="([^"]+)"/).flatten.map do |id|
          [id, number_of(body)]
        end
      end.to_h
    end

    before do
      terms = Array.new(12) { |i| "### term#{i}\n#{'x' * 300}\n" }.join
      BookDocs.write_file(File.join(docs, 'glossary.md'), terms)
      sut.call
    end

    it 'has a second glossary page' do
      expect(ids).to include('glossary_2')
    end

    it 'gives each term in the index the number of its page' do
      index = html.scan(%r{<section class="[^"]*" id="index.*?</section>}m)
      lines = index.join.scan(/href="#(term_[^"]+)".*?class="number">(\d+)</)
      expect(lines.size).to eq(12)
      expect(lines).to all(
        satisfy { |id, number| term_pages[id] == number.to_i }
      )
    end

    it 'gives no id two times' do
      expect(ids).to eq(ids.uniq)
    end
  end

  context 'when a pattern file is added' do
    before do
      BookDocs.write_file(
        File.join(docs, 'parts', '02_flow', '03_relay.md'),
        "# Relay\n\nPasses it on.\n\n---\n\nMore.\n"
      )
      sut.call
    end

    it 'adds its pages' do
      expect(ids).to include('relay', 'relay_2')
    end

    it 'adds its line to the contents with its page number' do
      expect(html).to include(
        '<a href="#relay"><span class="name">Relay</span>' \
        '<span class="number">14</span></a>'
      )
    end
  end
end

describe Book::Build, 'when it builds' do
  let(:docs) { BookDocs.write(Dir.mktmpdir('docs')) }
  let(:output) { File.join(Dir.mktmpdir('site'), 'index.html') }
  let(:sut) do
    described_class.new(docs: docs, output: output, edition: '2026-12-22')
  end

  it 'reads the glossary once' do
    expect(Book::Glossary).to receive(:new).once.and_call_original
    sut.call
  end

  it 'makes the units twice: for the numbers, then for the page' do
    expect(Book::Title).to receive(:new).twice.and_call_original
    sut.call
  end
end

describe Book::Build, 'with a link to no pattern' do
  let(:docs) { BookDocs.write(Dir.mktmpdir('docs')) }
  let(:output) { File.join(Dir.mktmpdir('site'), 'index.html') }

  it 'stops the build with the name and the file' do
    BookDocs.write_file(File.join(docs, 'preface.md'), "See [[Nope]].\n")
    sut = described_class.new(
      docs: docs, output: output, edition: '2026-12-22'
    )
    expect { sut.call }.to raise_error(
      "unknown pattern [[Nope]] in #{File.join(docs, 'preface.md')}"
    )
  end

  it 'stops the build with the name and the glossary file' do
    BookDocs.write_file(
      File.join(docs, 'glossary.md'), "### Agent\nSee [[Nope]].\n"
    )
    sut = described_class.new(
      docs: docs, output: output, edition: '2026-12-22'
    )
    expect { sut.call }.to raise_error(
      "unknown pattern [[Nope]] in #{File.join(docs, 'glossary.md')}"
    )
  end
end
