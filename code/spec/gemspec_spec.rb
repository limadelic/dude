require_relative '../lib/dude/guide/term'

RSpec.describe 'duder.gemspec' do
  let(:sut) { Gem::Specification.load(File.expand_path('../duder.gemspec', __dir__)) }

  it 'is named duder' do
    expect(sut.name).to eq 'duder'
  end

  it 'is authored by limadelic with no email' do
    expect(sut.authors).to eq ['limadelic']
    expect(sut.email).to be_nil
  end

  it 'links to the guide and to its source' do
    expect(sut.homepage).to eq 'https://xvcd.org/'
    expect(sut.metadata['source_code_uri'])
      .to eq 'https://github.com/limadelic/dude'
  end

  it 'ships the rubygems plugin that takes out what dude wrote' do
    expect(sut.files).to include('lib/rubygems_plugin.rb')
  end

  it 'ships the price rates json' do
    expect(sut.files).to include('lib/dude/status_line/price_rates.json')
  end

  it 'ships every file the terminal serves and its licences' do
    folder = Dude::Guide::Term::FOLDER
    names = Dude::Guide::Term::FILES.values.map(&:first)
    names += Dir.glob('LICENSE*', base: folder)
    names.each do |name|
      expect(sut.files).to include("lib/dude/guide/term/#{name}")
    end
  end

  it 'ships every page file the guide reads at run time' do
    folder = File.expand_path('../lib/dude/guide/page', __dir__)
    Dir.children(folder).each do |name|
      expect(sut.files).to include("lib/dude/guide/page/#{name}")
    end
  end

  it 'ships only the command and its library' do
    expect(sut.files.reject { |f| f.end_with?('.rb') })
      .to contain_exactly(
        'bin/dude',
        'lib/dude/guide/page/frame.html',
        'lib/dude/guide/page/guide.css',
        'lib/dude/guide/page/guide.js',
        'lib/dude/status_line/price_rates.json',
        'lib/dude/guide/term/LICENSE.addon-fit',
        'lib/dude/guide/term/LICENSE.xterm',
        'lib/dude/guide/term/addon-fit.js',
        'lib/dude/guide/term/xterm.css',
        'lib/dude/guide/term/xterm.js'
      )
  end

  it 'leaves out the cukes and specs' do
    expect(sut.files.grep(%r{\Alib/(cuke|spec)/})).to be_empty
  end
end
