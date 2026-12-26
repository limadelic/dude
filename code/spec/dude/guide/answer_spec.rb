require 'net/http'
require 'rbconfig'
require 'dude/guide/server'
require_relative '../../support/made_up_pages'
require_relative '../../support/made_up_roster'

RSpec.describe Dude::Guide::Server do
  include_context 'made-up roster'
  include MadeUpPages

  let(:page) { made_up_pages }
  let(:parts) { Struct.new(:call).new(nil) }
  let(:server) { described_class.new(Dude::Guide::Pages.new(page), parts) }
  let(:url) { URI(server.url) }
  let(:site) { "http://127.0.0.1:#{url.port}" }
  let(:cookie) { Net::HTTP.get_response(url)['Set-Cookie'].to_s[/\A[^;]+/] }
  let(:mine) { { 'Cookie' => cookie, 'Origin' => site } }
  let(:mark) { "\e]777;exit=3\a" }
  let(:form) { 'line=dude+version&rows=24&cols=80' }

  before do
    stub_const('Dude::Guide::Run::DUDE', [*child, script])
    url
    @thread = Thread.new { server.call }
    @thread.report_on_exception = false
  end

  after do
    server.stop
    @thread.join
  rescue IOError
    nil
  end

  def child
    [
      'env', '-u', 'RUBYOPT', '-u', 'RUBYLIB', RbConfig.ruby, '--disable-gems',
      '-e'
    ]
  end

  def script = "print 'x' * 100_000; exit 3"

  def post = Net::HTTP.post(URI("#{site}/run"), form, mine)

  it 'sends all 100 000 bytes, then the exit code' do
    answer = post
    expect(answer.code).to eq '200'
    expect(answer.body).to end_with mark
    expect(answer.body.delete_suffix(mark)).to eq 'x' * 100_000
  end
end
