require_relative '../spec_helper'
require_relative '../../book/sheets'

describe Book::Sheets do
  def pages(budget, blocks)
    described_class.new(budget: budget, blocks: blocks).pages
  end

  it 'keeps blocks on one page while they fit' do
    expect(pages(3, [[1, 'a'], [2, 'b']])).to eq(['ab'])
  end

  it 'starts a new page for a block that does not fit, and never cuts it' do
    expect(pages(3, [[2, 'a'], [2, 'b'], [1, 'c']])).to eq(%w[a bc])
  end

  it 'gives a block larger than the budget a page of its own' do
    expect(pages(3, [[1, 'a'], [5, 'big'], [1, 'c']])).to eq(%w[a big c])
  end
end
