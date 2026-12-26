require_relative '../spec_helper'
require 'dude/status_line/section_builder'
require 'dude/status_line/spend_cache'

describe Dude::StatusLine::SectionBuilder do
  include RR::DSL
  include_context 'made-up home'

  let(:builder) { described_class.new({}, nil, 0, 0, {}) }
  let(:subscription) do
    described_class.new({ 'rate_limits' => {} }, nil, 0, 0, {})
  end

  around do |example|
    path = ENV.fetch('PATH')
    example.run
  ensure
    ENV['PATH'] = path
  end

  def mark(name) = File.join(ENV.fetch('HOME'), name)

  def false_security
    bin = File.join(ENV.fetch('HOME'), 'bin')
    FileUtils.mkdir_p(bin)
    write_security(File.join(bin, 'security'))
    ENV['PATH'] = "#{bin}:#{ENV.fetch('PATH')}"
  end

  def write_security(path)
    File.write(path, "#!/bin/sh\ntouch #{mark('security.mark')}\nexit 1\n")
    File.chmod(0o755, path)
  end

  def spend_path = File.expand_path('~/.claude/.spend-cache.json')

  def net_stand_in
    stub(Dude::StatusLine::AnthropicSpendClient).new { net_called }
    stub(Net::HTTP).new { net_called }
  end

  def net_called
    File.write(mark('net.mark'), '')
    raise 'net call'
  end

  def save_spend(spend, at = Time.now)
    FileUtils.mkdir_p(File.expand_path('~/.claude'))
    data = { 'updated_at' => at.iso8601, 'spend' => spend, 'limit' => nil }
    File.write(spend_path, JSON.generate(data))
  end

  def expect_quiet
    expect(File.exist?(mark('security.mark'))).to be false
    expect(File.exist?(mark('net.mark'))).to be false
  end

  describe 'under DUDE_GUIDE' do
    around do |example|
      ENV['DUDE_GUIDE'] = '1'
      example.run
    ensure
      ENV.delete('DUDE_GUIDE')
    end

    before do
      false_security
      net_stand_in
    end

    it '(a) a fresh saved spend shows with no token and no net' do
      save_spend(12.5)

      expect(builder.build(['usage']).compact).to eq ['🌞 $12.50', '🌛 $12.50']
      expect_quiet
    end

    it '(b) an old saved spend shows with no token and no net' do
      save_spend(12.5, Time.now - (3 * 24 * 3600))

      expect(builder.build(['usage']).compact).to eq ['🌞 $12.50', '🌛 $12.50']
      expect_quiet
    end

    it '(c) no saved spend shows nothing with no token and no net' do
      expect(builder.build(['usage']).compact).to eq []
      expect_quiet
    end

    it '(d) a subscription reads no token and no net' do
      subscription.build(['usage'])

      expect_quiet
    end

    it '(e) an enterprise whole bar reads no token and no net' do
      save_spend(12.5)
      builder.build(described_class::PIECES.keys)

      expect_quiet
    end

    it 'bar shows its other pieces with no saved spend' do
      expect(builder.build(%w[context usage]).compact.size).to eq 1
    end
  end

  describe 'without DUDE_GUIDE' do
    before do
      false_security
      net_stand_in
    end

    it 'calls the false security, so the stand-in is proved' do
      builder.build(['usage'])

      expect(File.exist?(mark('security.mark'))).to be true
      expect(File.exist?(mark('net.mark'))).to be false
    end
  end

  describe 'without DUDE_GUIDE, with the token reader' do
    it 'still asks the token reader for an enterprise account' do
      mock(Dude::StatusLine::AnthropicToken).fetch { '' }
      dont_allow(Dude::StatusLine::AnthropicSpendClient).new

      expect(builder.build(['usage']).compact).to eq []
    end
  end
end
