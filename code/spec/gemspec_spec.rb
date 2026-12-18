RSpec.describe 'dude.gemspec' do
  let(:gemspec) { Gem::Specification.load(File.expand_path('../dude.gemspec', __dir__)) }

  it 'ships the price rates json' do
    expect(gemspec.files).to include('lib/dude/status_line/price_rates.json')
  end
end
