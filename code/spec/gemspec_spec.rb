RSpec.describe 'dude.gemspec' do
  let(:sut) { Gem::Specification.load(File.expand_path('../dude.gemspec', __dir__)) }

  it 'ships the price rates json' do
    expect(sut.files).to include('lib/dude/status_line/price_rates.json')
  end
end
