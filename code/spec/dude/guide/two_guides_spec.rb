require 'tmpdir'
require 'dude/guide'
require_relative '../../support/made_up_pages'

RSpec.describe 'two guides at once' do
  include MadeUpPages

  let(:home) { Dir.mktmpdir }
  let(:path) { File.join(home, 'guide.json') }
  let(:page) { Dude::Guide::Download::Page.new('<main>Hello dude</main>', '"e"') }
  let(:parts) { Struct.new(:call).new(nil) }
  let(:pages) { Dude::Guide::Pages.new(made_up_pages) }
  let(:servers) { Array.new(2) { Dude::Guide::Server.new(pages, parts) } }

  before do
    Dude::Guide::Saved.new(path).write(page, Time.now.to_i)
  end

  after { servers.each(&:stop) }

  it 'gives each guide its own port and token' do
    urls = servers.map { |server| URI(server.url) }
    expect(urls.map(&:port).uniq.size).to eq 2
    expect(urls.map { |uri| uri.query }.uniq.size).to eq 2
  end

  it 'keeps the saved copy of the book after both start' do
    servers.each do |server|
      Thread.new { server.call }.report_on_exception = false
    end
    expect(Dude::Guide::Saved.new(path).read.text).to eq page.text
  end
end
