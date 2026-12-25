require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/dude_list'
require_relative '../../lib/dude/transcript/dude_usage'

describe Dude::StatusLine::DudeList do
  include_context 'band spec setup'

  let(:dude_usage) do
    mock_dude_usage(
      costs: { 'dude-1' => 10, 'dude-2' => 8, 'dude-3' => 5 },
      active_count: 3
    )
  end

  let(:registry) do
    mock_registry(
      'dude' => { 'id' => 'dude-1', 'emoji' => '🧙' },
      'other_dude' => { 'id' => 'dude-2', 'emoji' => '🎯' },
      'third' => { 'id' => 'dude-3', 'emoji' => '🔥' }
    )
  end

  let(:sut) { described_class.new(dude_usage, registry) }

  describe '#call' do
    context 'when all dudes are green (ratio < 2)' do
      it 'returns empty string' do
        expect(sut.call).to eq('')
      end
    end

    context 'when one dude is yellow' do
      let(:dude_usage) do
        mock_dude_usage(
          costs: { 'dude-1' => 30, 'dude-2' => 10, 'dude-3' => 5 },
          active_count: 3
        )
      end

      it 'returns emoji with yellow band background' do
        result = sut.call
        expect(result).to include('🧙')
        expect(result).to include("\033[48;5;226m")
        expect(result).to include("\033[0m")
      end
    end

    context 'when one dude is red' do
      let(:dude_usage) do
        mock_dude_usage(
          costs: {
            'dude-1' => 90, 'dude-2' => 10, 'dude-3' => 10, 'dude-4' => 10
          },
          active_count: 4
        )
      end

      let(:registry) do
        mock_registry(
          'dude' => { 'id' => 'dude-1', 'emoji' => '🧙' },
          'other_dude' => { 'id' => 'dude-2', 'emoji' => '🎯' },
          'third' => { 'id' => 'dude-3', 'emoji' => '🔥' },
          'fourth' => { 'id' => 'dude-4', 'emoji' => '💧' }
        )
      end

      it 'returns emoji with red band background' do
        result = sut.call
        expect(result).to include('🧙')
        expect(result).to include("\033[41m")
        expect(result).to include("\033[0m")
      end
    end

    context 'when ordering hottest first' do
      let(:dude_usage) do
        mock_dude_usage(
          costs: {
            'dude-1' => 600, 'dude-2' => 500, 'dude-3' => 100, 'dude-4' => 100,
            'dude-5' => 100, 'dude-6' => 100
          },
          active_count: 6
        )
      end

      let(:registry) do
        mock_registry(
          'dude' => { 'id' => 'dude-1', 'emoji' => '🧙' },
          'other_dude' => { 'id' => 'dude-2', 'emoji' => '🎯' },
          'third' => { 'id' => 'dude-3', 'emoji' => '🔥' },
          'fourth' => { 'id' => 'dude-4', 'emoji' => '💧' },
          'fifth' => { 'id' => 'dude-5', 'emoji' => '⚡' },
          'sixth' => { 'id' => 'dude-6', 'emoji' => '🌪️' }
        )
      end

      it 'orders by cost descending' do
        result = sut.call
        expect(result).to match(/🧙.*🎯/)
      end
    end

    context 'when more than 6 hot dudes' do
      let(:dude_usage) do
        costs = {}
        (1..7).each { |i| costs["silo-#{i}"] = 800 }
        (8..15).each { |i| costs["silo-#{i}"] = 50 }
        mock_dude_usage(costs: costs, active_count: 15)
      end

      let(:registry) do
        registry_data = {}
        (1..7).each do |i|
          registry_data["dude#{i}"] = build_dude_data(i, "#{i}️⃣")
        end
        (8..15).each do |i|
          registry_data["dude#{i}"] = build_dude_data(i, "#{i % 10}️⃣")
        end
        mock_registry(registry_data)
      end

      it 'shows 6 emojis and appends +N' do
        result = sut.call
        expect(result).to match(/\+1/)
        emoji_count = result.scan(/\d️⃣/).length
        expect(emoji_count).to eq(6)
      end
    end

    context 'when dude has no emoji' do
      let(:dude_usage) do
        mock_dude_usage(
          costs: {
            'dude-1' => 1000, 'dude-2' => 100, 'dude-3' => 900, 'dude-4' => 100,
            'dude-5' => 100, 'dude-6' => 100, 'dude-7' => 100, 'dude-8' => 100
          },
          active_count: 8
        )
      end

      let(:registry) do
        mock_registry(
          'dude' => { 'id' => 'dude-1', 'emoji' => '🧙' },
          'other_dude' => { 'id' => 'dude-2', 'emoji' => nil },
          'third' => { 'id' => 'dude-3', 'emoji' => '🔥' },
          'fourth' => { 'id' => 'dude-4', 'emoji' => '💧' },
          'fifth' => { 'id' => 'dude-5', 'emoji' => '⚡' },
          'sixth' => { 'id' => 'dude-6', 'emoji' => '🌪️' },
          'seventh' => { 'id' => 'dude-7', 'emoji' => '🌊' },
          'eighth' => { 'id' => 'dude-8', 'emoji' => '🌪️' }
        )
      end

      it 'skips dude with nil emoji' do
        result = sut.call
        expect(result).not_to include('dude-2')
        expect(result).to include('🧙')
        expect(result).to include('🔥')
      end
    end

    context 'when other dude is present' do
      let(:dude_usage) do
        mock_dude_usage(
          costs: { 'dude-1' => 30, 'dude-2' => 10, 'other' => 100 },
          active_count: 3
        )
      end

      let(:registry) do
        mock_registry(
          'dude' => { 'id' => 'dude-1', 'emoji' => '🧙' },
          'other_dude' => { 'id' => 'dude-2', 'emoji' => '🎯' },
          'other' => { 'id' => 'other', 'emoji' => '❓' }
        )
      end

      it 'excludes other from list' do
        result = sut.call
        expect(result).not_to include('❓')
      end
    end
  end

  private

  def mock_dude_usage(costs:, active_count:)
    double('DudeUsage').tap { |u| stub_dude_usage(u, costs, active_count) }
  end

  def stub_dude_usage(usage, costs, active_count)
    stub_sessions(usage, costs.keys.to_h { |k| [k, k] })
    allow(usage).to receive(:cost) { |id| costs[id] || 0 }
    allow(usage).to receive(:active_count).and_return(active_count)
    stub_ratio(usage, costs, active_count)
  end

  def stub_sessions(usage, sessions_to_dudes)
    allow(usage).to receive(:instance_variable_get)
      .with(:@sessions_to_dudes).and_return(sessions_to_dudes)
  end

  def stub_ratio(usage, costs, active_count)
    allow(usage).to receive(:ratio) do |id|
      calculate_ratio(id, costs, active_count)
    end
  end

  def calculate_ratio(dude_id, costs, active_count)
    cost = costs[dude_id] || 0
    return nil if cost == 0

    average = costs.values.sum / active_count.to_f
    cost / average
  end

  def build_dude_data(i, emoji)
    { 'id' => "silo-#{i}", 'emoji' => emoji }
  end

  def mock_registry(dudes_data)
    registry = double('registry')
    allow(registry).to receive(:instance_variable_get)
      .with(:@roster)
      .and_return(dudes_data)
    allow(registry).to receive(:emoji) { |n| dudes_data[n]&.dig('emoji') }
    allow(registry).to receive(:dude_id) { |n| dudes_data[n]&.dig('id') }
    registry
  end
end
