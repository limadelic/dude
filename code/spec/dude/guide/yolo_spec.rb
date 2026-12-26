require 'json'
require 'net/http'
require 'rbconfig'
require 'tmpdir'
require 'dude/guide/server'
require_relative '../../support/made_up_pages'
require_relative '../../support/made_up_roster'

RSpec.describe Dude::Guide::Server do
  include_context 'made-up roster'
  include MadeUpPages

  let(:folder) { Dir.mktmpdir }
  let(:marker) { "#{folder}/started" }
  let(:page) { made_up_pages }
  let(:parts) { Struct.new(:call).new(nil) }
  let(:server) { described_class.new(Dude::Guide::Pages.new(page), parts) }
  let(:url) { URI(server.url) }
  let(:site) { "http://127.0.0.1:#{url.port}" }
  let(:cookie) { Net::HTTP.get_response(url)['Set-Cookie'].to_s[/\A[^;]+/] }
  let(:mine) { { 'Cookie' => cookie, 'Origin' => site } }
  let(:text) do
    'This starts Claude on your machine with no permission prompts: ' \
      'it changes files and runs commands without asking you. y/n'
  end
  let(:script) { "File.write('#{marker}', 'x'); puts 'yolo ready'" }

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

  def child = ['env', '-u', 'RUBYOPT', '-u', 'RUBYLIB', RbConfig.ruby, '-e']

  def post(line, code: nil)
    form = { line:, rows: 24, cols: 80, code: }.compact
    Net::HTTP.post(URI("#{site}/run"), URI.encode_www_form(form), mine)
  end

  def asked = JSON.parse(post('dude yolo').body).fetch('code')

  def started? = File.exist?(marker)

  it 'asks first and starts nothing' do
    answer = post('dude yolo')
    expect(answer.code).to eq '428'
    expect(JSON.parse(answer.body))
      .to match('question' => text, 'code' => /\A[\w-]{43}\z/)
    expect(started?).to be false
  end

  it 'starts the program with the right code, under a run id' do
    answer = post('dude yolo', code: asked)
    expect(answer.code).to eq '200'
    expect(answer['Run']).to match(/\A[\w-]{22}\z/)
    expect(answer.body).to include 'yolo ready'
    expect(started?).to be true
  end

  it 'runs nothing on a wrong code' do
    asked
    expect(post('dude yolo', code: 'x' * 43).code).to eq '410'
    expect(started?).to be false
  end

  it 'runs nothing on an old code' do
    old = asked
    asked
    expect(post('dude yolo', code: old).code).to eq '410'
    expect(started?).to be false
  end

  it 'refuses dude yolo now with no question and starts nothing' do
    answer = post('dude yolo now')
    expect(answer.code).to eq '422'
    expect(answer.body).not_to include 'question'
    expect(started?).to be false
  end
end
