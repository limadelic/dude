require 'tmpdir'
require 'dude/guide/pages'

RSpec.describe Dude::Guide::Pages do
  subject(:pages) { described_class.new(folder) }

  let(:folder) { Dir.mktmpdir }

  before do
    File.write("#{folder}/frame.html", '<title></title>')
    File.write("#{folder}/guide.css", 'css')
    File.write("#{folder}/guide.js", 'js')
    File.write("#{folder}/VERSION", 'abc')
  end

  it 'knows when the frame is packed' do
    expect(pages).to be_packed
    expect(described_class.new(Dir.mktmpdir)).not_to be_packed
  end

  it 'loads the frame' do
    expect(pages.frame).to eq '<title></title>'
  end

  it 'gives the css and the js with their types' do
    expect(pages.asset('/guide.css')).to eq 'css'
    expect(pages.type('/guide.css')).to eq 'text/css; charset=utf-8'
    expect(pages.asset('/guide.js')).to eq 'js'
    expect(pages.type('/guide.js')).to eq 'text/javascript; charset=utf-8'
  end

  it 'gives no other file' do
    expect(pages.asset?('/VERSION')).to be false
    expect(pages.asset?('/frame.html')).to be false
    expect(pages.asset?('/../guide.js')).to be false
  end

  it 'serves no path that leaves the folder' do
    paths = ['/%2e%2e/guide.js', '//etc/passwd', '/etc/passwd']
    expect(paths.map { |path| pages.asset?(path) }).to all(be false)
  end

  it 'serves no file that links out of the folder' do
    outside = Dir.mktmpdir
    File.write("#{outside}/secret.css", 'secret')
    linked = Dir.mktmpdir
    File.symlink("#{outside}/secret.css", "#{linked}/guide.css")
    expect(described_class.new(linked).asset('/guide.css')).to be_nil
  end

  it 'has no frame when nothing is packed' do
    expect(described_class.new("#{folder}/none").frame).to be_nil
  end
end
