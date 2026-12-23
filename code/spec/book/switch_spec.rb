require_relative '../spec_helper'
require_relative '../../book/switch'

describe Book::Switch do
  let(:html) { described_class.new(classic: 'painted', matrix: 'neon').html }

  it 'is a labelled nav with one button for each version' do
    expect(html).to start_with('<nav class="themes" aria-label="Theme">')
    expect(html.scan('<button').size).to eq(2)
  end

  it 'names each button with a label and a title' do
    expect(html).to include(
      'aria-label="Classic" title="Classic"',
      'aria-label="Matrix" title="Matrix"'
    )
  end

  it 'shows the dude of the version it goes to' do
    expect(html).to match(/data-pick="classic"[^>]*><img src="painted"/)
    expect(html).to match(/data-pick="matrix"[^>]*><img src="neon"/)
  end

  it 'leaves the name to the button, not the picture' do
    expect(html.scan('alt=""').size).to eq(2)
  end
end
