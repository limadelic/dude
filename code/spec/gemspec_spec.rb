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
    expect(sut.homepage).to eq 'https://limadelic.github.io/xvcd/guide/'
    expect(sut.metadata['source_code_uri'])
      .to eq 'https://github.com/limadelic/dude'
  end

  it 'ships the rubygems plugin that takes out what dude wrote' do
    expect(sut.files).to include('lib/rubygems_plugin.rb')
  end

  it 'ships the price rates json' do
    expect(sut.files).to include('lib/dude/status_line/price_rates.json')
  end

  it 'ships only the command and its library' do
    expect(sut.files.reject { |f| f.end_with?('.rb') })
      .to contain_exactly(
        'bin/dude',
        'lib/dude/status_line/price_rates.json'
      )
  end

  it 'leaves out the cukes and specs' do
    expect(sut.files.grep(%r{\Alib/(cuke|spec)/})).to be_empty
  end
end
