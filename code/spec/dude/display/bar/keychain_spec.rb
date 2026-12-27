require_relative '../../../spec_helper'
require 'dude/status_line/section_builder'
require 'dude/status_line/spend/spend_cache'

describe Dude::StatusLine::SectionBuilder do
  include RR::DSL
  include_context 'made-up home'

  before { stub(ENV).[]('TERMINAL_EMULATOR') { nil } }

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
    stub(Dude::StatusLine::Spend::AnthropicSpendClient).new { net_called }
    stub(Net::HTTP).new { net_called }
  end

  def net_called
    File.write(mark('net.mark'), '')
    raise 'net call'
  end

  def save_spend(spend, at = Time.now, limit = nil)
    FileUtils.mkdir_p(File.expand_path('~/.claude'))
    data = { 'updated_at' => at.iso8601, 'spend' => spend, 'limit' => limit }
    File.write(spend_path, JSON.generate(data))
  end

  def save_status(date)
    File.write(
      File.join(ENV.fetch('HOME'), '.claude', 'status.json'),
      JSON.generate(
        'date' => date.to_s, 'spent' => 5,
        'month_spend_at_day_start' => 5, 'days_left' => 10
      )
    )
  end

  def home_files
    Dir.glob(File.join(ENV.fetch('HOME'), '**', '*'), File::FNM_DOTMATCH)
      .reject { |f| File.directory?(f) }
      .to_h { |f| [f, File.read(f)] }
  end

  def plain(pieces)
    pieces.compact.map { |piece| Dude::StatusLine::Format.strip(piece) }
  end

  def expect_quiet
    expect(File.exist?(mark('security.mark'))).to be false
    expect(File.exist?(mark('net.mark'))).to be false
  end

  describe 'under DUDE_NO_KEYCHAIN' do
    around do |example|
      ENV['DUDE_NO_KEYCHAIN'] = '1'
      example.run
    ensure
      ENV.delete('DUDE_NO_KEYCHAIN')
    end

    before do
      false_security
      net_stand_in
    end

    it '(a) a fresh saved spend shows with no token and no net' do
      save_spend(12.5)

      expect(builder.build(['usage']).compact).to eq ['🌞 $0.00', '🌛 $12.50']
      expect_quiet
    end

    it '(b) an old saved spend shows with no token and no net' do
      save_spend(12.5, Time.now - (3 * 24 * 3600))

      expect(builder.build(['usage']).compact).to eq ['🌞 $0.00', '🌛 $12.50']
      expect_quiet
    end

    it '(f) a limit with no status.json shows the sun at 0 and the moon' do
      save_spend(12.5, Time.now, 100)
      before = home_files

      expect(plain(builder.build(['usage']))).to eq [
        "🌞 #{'░' * 9}", "🌛 █#{'░' * 8}"
      ]
      expect(home_files).to eq before
      expect_quiet
    end

    it '(g) a limit with a status.json of yesterday shows the same' do
      save_spend(12.5, Time.now, 100)
      save_status(Date.today - 1)
      before = home_files

      expect(plain(builder.build(['usage']))).to eq [
        "🌞 #{'░' * 9}", "🌛 █#{'░' * 8}"
      ]
      expect(home_files).to eq before
      expect_quiet
    end

    it '(h) no limit with no status.json shows the day at $0.00' do
      save_spend(12.5)
      before = home_files

      expect(builder.build(['usage']).compact).to eq ['🌞 $0.00', '🌛 $12.50']
      expect(home_files).to eq before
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

  describe 'without DUDE_NO_KEYCHAIN' do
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

  describe 'without DUDE_NO_KEYCHAIN, with the token reader' do
    it 'still asks the token reader for an enterprise account' do
      mock(Dude::StatusLine::Spend::AnthropicToken).fetch { '' }
      dont_allow(Dude::StatusLine::Spend::AnthropicSpendClient).new

      expect(builder.build(['usage']).compact).to eq []
    end
  end
end
