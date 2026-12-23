require_relative '../spec_helper'
require_relative '../../book/term'

describe Book::Term do
  it 'gives a name with a space, a dash and capitals an id of a-z, 0-9 and _' do
    term = described_class.new('Fire-Map Way', 'Hot.')
    expect(term.id).to eq('term_fire_map_way')
  end
end
