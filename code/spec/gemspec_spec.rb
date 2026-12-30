RSpec.describe 'duder.gemspec' do
  let(:sut) do
    Gem::Specification.load(File.expand_path('../duder.gemspec', __dir__))
  end
  let(:json) { 'lib/dude/usage/price_rates.json' }
  let(:forms) { 'lib/dude/interface/help/forms.json' }
  let(:source) { 'https://github.com/limadelic/dude' }
  let(:bare) { sut.files.reject { |f| f.end_with?('.rb') } }
  let(:kept) do
    sut.files.grep(%r{\A(spec|features|lib/spec|lib/cuke)(/|\.rb\z)})
  end

  it 'is named duder' do
    expect(sut.name).to eq 'duder'
  end

  it 'is authored by limadelic' do
    expect(sut.authors).to eq ['limadelic']
  end

  it 'has no author email' do
    expect(sut.email).to be_nil
  end

  it 'links to the homepage' do
    expect(sut.homepage).to eq 'https://xvcd.org/'
  end

  it 'links to its source code' do
    expect(sut.metadata['source_code_uri']).to eq source
  end

  it 'ships the rubygems plugin that takes out what dude wrote' do
    expect(sut.files).to include('lib/rubygems_plugin.rb')
  end

  it 'ships the price rates json' do
    expect(sut.files).to include(json)
  end

  it 'ships the help forms json' do
    expect(sut.files).to include(forms)
  end

  it 'ships just the command and json' do
    expect(bare).to eq(['bin/dude', forms, json])
  end

  it 'leaves out the cukes and specs' do
    expect(kept).to be_empty
  end
end
