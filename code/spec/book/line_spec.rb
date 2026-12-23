require_relative '../spec_helper'
require_relative '../../book/line'

describe Book::Line do
  it 'links a pattern with its name and page number' do
    line = described_class.new(
      kind: 'pattern', id: 'observer', name: 'Observer', number: 8
    )
    expect(line.to_s).to eq(
      '<li class="pattern"><a href="#observer">' \
      '<span class="name">Observer</span>' \
      '<span class="number">8</span></a></li>'
    )
  end

  it 'links a part with its name and page number' do
    line = described_class.new(
      kind: 'part', id: 'orders', name: 'Orders', number: 6
    )
    expect(line.to_s).to eq(
      '<li class="part"><a href="#orders">' \
      '<span class="name">Orders</span>' \
      '<span class="number">6</span></a></li>'
    )
  end

  it 'escapes a name once, so its html is right' do
    line = described_class.new(
      kind: 'pattern', id: 'maps', name: "Map's & <Fire>", number: 1
    )
    expect(line.to_s).to include(
      '<span class="name">Map&#39;s &amp; &lt;Fire&gt;</span>'
    )
  end
end
