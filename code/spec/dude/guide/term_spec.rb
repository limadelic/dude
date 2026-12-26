require 'dude/guide/term'

RSpec.describe Dude::Guide::Term do
  let(:js) { 'text/javascript; charset=utf-8' }
  let(:css) { 'text/css; charset=utf-8' }

  it 'serves the terminal, the fit addon and the style' do
    expect(described_class.file?('/term/xterm.js')).to be true
    expect(described_class.file?('/term/fit.js')).to be true
    expect(described_class.file?('/term/xterm.css')).to be true
  end

  it 'serves no other path' do
    expect(described_class.file?('/term/other.js')).to be false
  end

  it 'reads a file as bytes' do
    bytes = described_class.read('/term/xterm.css')
    path = File.join(described_class::FOLDER, 'xterm.css')
    expect(bytes).to eq File.binread(path)
    expect(bytes.encoding).to eq Encoding::BINARY
  end

  it 'types each script as javascript' do
    expect(described_class.type('/term/xterm.js')).to eq js
    expect(described_class.type('/term/fit.js')).to eq js
  end

  it 'types the style as css' do
    expect(described_class.type('/term/xterm.css')).to eq css
  end
end
