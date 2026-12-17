require_relative '../../spec_helper'
require_relative '../../../lib/dude/dom/list'
require_relative '../../../lib/dude/helpers/cli'

describe Dude::Dom::List do
  include RR::DSL

  let(:path) { '/fixture/silos.json' }
  let(:roster) do
    {
      'doms' => {
        'dude' => { 'label' => '~/dom/dude', 'path' => '/fixture/dude' },
        'silo' => {
          'label' => '~/dom/silo', 'path' => '/fixture/silo', 'don' => 'silo'
        },
        'pf' => { 'label' => '~/dom/pf', 'path' => '/fixture/pf' }
      },
      'silos' => {
        'dude' => { 'dom' => 'dude' },
        'code' => { 'dom' => 'dude' },
        'silo' => { 'dom' => 'silo' }
      }
    }
  end

  before do
    stub(File).read(path) { JSON.generate(roster) }
  end

  describe 'call' do
    it 'prints one aligned line per dom in roster order' do
      expect(described_class.new(path).call).to eq(
        [
          'dude  ~/dom/dude  -     2',
          'silo  ~/dom/silo  silo  1',
          'pf    ~/dom/pf    -     0'
        ].join("\n")
      )
    end
  end
end

describe Dude::Helpers::Cli do
  include RR::DSL

  let(:list) { Object.new }

  before do
    stub(Dude::Dom::List).new { list }
  end

  it 'prints the doms list' do
    stub(list).call { 'dude  ~/dom/dude  -  2' }
    expect { described_class.new.doms }
      .to output("dude  ~/dom/dude  -  2\n").to_stdout
  end
end
