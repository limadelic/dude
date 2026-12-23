require_relative '../spec_helper'
require_relative '../../book/switch'

describe Book::Switch do
  let(:html) { described_class.new.html }

  it 'is a labelled nav with two buttons' do
    expect(html).to start_with('<nav class="themes" aria-label="Theme">')
    expect(html.scan('<button').size).to eq(2)
  end

  it 'picks classic and matrix by data-pick' do
    expect(html).to include('data-pick="classic"', 'data-pick="matrix"')
  end

  it 'names each button with a label and a title' do
    expect(html).to include(
      'aria-label="Classic" title="Classic"',
      'aria-label="Matrix" title="Matrix"'
    )
  end

  it 'presses classic and not matrix at first' do
    expect(html).to include('aria-pressed="true"', 'aria-pressed="false"')
    expect(html).to match(/data-pick="classic".*aria-pressed="true"/)
  end

  it 'draws the icons with the drawer line style' do
    expect(html.scan('<svg width="22" height="22"').size).to eq(2)
    expect(html).to include('stroke="currentColor"')
  end

  it 'hides the icons from assistive tech' do
    expect(html.scan('aria-hidden="true"').size).to eq(2)
  end
end
