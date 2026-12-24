require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/dudes'
require_relative '../examples/shared'
require 'json'

describe Dude::StatusLine::Dudes do
  include RR::DSL
  include_context 'StatusLine helpers'

  let(:sut) {
    described_class.new(session_data, dudes_data, dude_dir, context_pct)
  }
  let(:session_data) { session }
  let(:dudes_data) { default_dudes }
  let(:dude_dir) { '/tmp' }
  let(:context_pct) { 25 }

  def make_dude(name:, icon:, messages:, context:, is_current:, is_abiding:)
    dude = Object.new
    [
      [:name, name], [:icon, icon], [:messages, messages],
      [:context, context], [:is_current?, is_current],
      [:is_abiding?, is_abiding]
    ].each do |method, value|
      stub(dude).__send__(method) { value }
    end
    dude
  end

  def strip(s)
    s.gsub(/\e\[[0-9;]*m/, '')
  end

  let(:default_dudes) do
    [
      make_dude(
        name: 'dude', icon: '🎳', messages: 0, context: 25,
        is_current: true, is_abiding: true
      ),
      make_dude(
        name: 'rec', icon: '🔴', messages: 3, context: 50,
        is_current: false, is_abiding: true
      ),
      make_dude(
        name: 'smith', icon: '🤖', messages: 0, context: 80,
        is_current: false, is_abiding: true
      )
    ]
  end

  describe '#to_s' do
    it 'shows dude icons' do
      output = sut.to_s
      expect(output).to include('🎳', '🔴', '🤖')
    end

    it 'shows message count superscript' do
      output = sut.to_s
      expect(output).to match(/🔴 ?³/)
    end

    it 'shows zero superscript' do
      output = sut.to_s
      expect(output).to match(/🎳 ?⁰/)
    end

    it 'highlights current dude with background' do
      output = sut.to_s
      expect(output).to include("\e[42m\e[97m🎳")
    end

    it 'does not highlight non-current dude' do
      output = sut.to_s
      expect(output).not_to include("\e[42m\e[97m🔴")
    end

    context 'yellow dude at context 50' do
      let(:dudes_data) do
        [
          make_dude(
            name: 'dude', icon: '🎳', messages: 0, context: 50,
            is_current: true, is_abiding: true
          )
        ]
      end
      let(:context_pct) { 50 }

      it 'highlights current yellow dude with black text' do
        output = sut.to_s
        expect(output).to include("\e[48;5;226m\e[30m🎳")
      end
    end
  end

  describe '#to_s - abide watcher status' do
    context 'not abiding' do
      let(:dudes_data) do
        [
          make_dude(
            name: 'rec', icon: '🔴', messages: 3, context: 50,
            is_current: false, is_abiding: false
          )
        ]
      end

      context 'at context 50' do
        let(:context_pct) { 50 }

        it 'shows ˣ with context color' do
          output = sut.to_s
          expect(output).to include("\e[38;5;226m🔴", "ˣ")
        end
      end

      context 'at low context 10' do
        let(:dudes_data) do
          [
            make_dude(
              name: 'rec', icon: '🔴', messages: 0, context: 10,
              is_current: false, is_abiding: false
            )
          ]
        end

        it 'shows green ˣ with low context' do
          output = sut.to_s
          expect(output).to include("\e[32m🔴", "ˣ")
        end
      end

      context 'current not-abiding dude at context 25' do
        let(:dudes_data) do
          [
            make_dude(
              name: 'rec', icon: '🔴', messages: 0, context: 25,
              is_current: true, is_abiding: false
            )
          ]
        end

        it 'has background highlight' do
          output = sut.to_s
          expect(output).to include("\e[42m\e[97m🔴", "ˣ")
        end
      end

      context 'at high context 80' do
        let(:dudes_data) do
          [
            make_dude(
              name: 'rec', icon: '🔴', messages: 0, context: 80,
              is_current: false, is_abiding: false
            )
          ]
        end

        it 'shows red ˣ with high context' do
          output = sut.to_s
          expect(output).to include("\e[31m🔴", "ˣ")
        end
      end
    end

    context 'abiding' do
      let(:dudes_data) do
        [
          make_dude(
            name: 'rec', icon: '🔴', messages: 3, context: 50,
            is_current: false, is_abiding: true
          )
        ]
      end

      it 'shows message count' do
        output = sut.to_s
        expect(output).to match(/🔴 ?³/)
      end
    end
  end

  describe '#tick' do
    let(:dude_dir) { '/fixture/dude' }
    let(:home) { '/fixture/home/.claude' }
    let(:home_status) { {} }
    let(:context_pct) { 25 }
    let(:session_data) { { 'session_id' => 'sid' } }
    let(:saves) { [] }

    before do
      stub(Dude::StatusLine::StatusFile).home { home }
      stub(Dude::StatusLine::StatusFile).load(home) { home_status.dup }
      stub(Dude::StatusLine::StatusFile).load(dude_dir) { {} }
      stub(Dude::StatusLine::StatusFile)
        .save(anything, anything) { |dir, status| saves << [dir, status] }
      stub(Dir).exist?(dude_dir) { true }
    end

    def base_saves
      saves.select { |dir, _| dir == home }
    end

    def color_saves
      saves.select { |dir, _| dir == dude_dir }
    end

    def saved_base
      base_saves.last.last['base']
    end

    context 'without a stored base' do
      it 'stores the current usage as the base of the session' do
        sut.tick
        expect(saved_base).to eq('sid' => 25)
      end

      it 'saves the base file once' do
        sut.tick
        expect(base_saves.size).to eq(1)
      end

      it 'returns the current usage as the base' do
        expect(sut.tick).to eq(25)
      end
    end

    context 'without a stored base and no usage yet' do
      let(:context_pct) { 0 }

      it 'returns 0 as the base' do
        expect(sut.tick).to eq(0)
      end

      it 'saves no base file' do
        sut.tick
        expect(base_saves).to be_empty
      end
    end

    context 'with a stored base for the session' do
      let(:home_status) { { 'base' => { 'sid' => 10 } } }
      let(:context_pct) { 60 }

      it 'returns the stored base while the usage changes' do
        expect(sut.tick).to eq(10)
      end

      it 'does not save the base file while its entry exists' do
        sut.tick
        expect(base_saves).to be_empty
      end

      context 'with usage 0' do
        let(:context_pct) { 0 }

        it 'keeps the stored base' do
          expect(sut.tick).to eq(10)
        end

        it 'saves no base file' do
          sut.tick
          expect(base_saves).to be_empty
        end
      end
    end

    context 'with a stored base above the usage' do
      let(:home_status) { { 'base' => { 'sid' => 98, 'other' => 10 } } }
      let(:context_pct) { 38 }

      it 'returns the current usage as the base' do
        expect(sut.tick).to eq(38)
      end

      it 'stores the current usage and keeps the other bases' do
        sut.tick
        expect(saved_base).to eq('sid' => 38, 'other' => 10)
      end
    end

    context 'with the base of another session in the file' do
      let(:home_status) { { 'base' => { 'other' => 10 } } }

      it 'keeps the other base and stores its own' do
        sut.tick
        expect(saved_base).to eq('other' => 10, 'sid' => 25)
      end

      it 'returns the current usage as the base of the session' do
        expect(sut.tick).to eq(25)
      end
    end

    context 'with the old number form of the base' do
      let(:home_status) { { 'base' => 10 } }

      it 'replaces it with a map of the session' do
        sut.tick
        expect(saved_base).to eq('sid' => 25)
      end

      it 'returns the current usage as the base' do
        expect(sut.tick).to eq(25)
      end
    end

    context 'when the dude dir is missing' do
      before { stub(Dir).exist?(dude_dir) { false } }

      it 'writes no color status' do
        sut.tick
        expect(color_saves).to be_empty
      end

      it 'returns the current usage as the base' do
        expect(sut.tick).to eq(25)
      end
    end

    context 'context color' do
      [
        [0, 'green'], [32, 'green'], [33, 'yellow'],
        [66, 'yellow'], [67, 'red'], [100, 'red']
      ].each do |pct, color|
        context "at #{pct}%" do
          let(:context_pct) { pct }

          it "stores #{color}" do
            sut.tick
            expect(color_saves.last.last).to eq('color' => color)
          end
        end
      end
    end
  end

  describe 'initialization' do
    context 'with invalid JSON in session_data' do
      let(:invalid_session) { '{"data": "value"}' }
      let(:session_data) { invalid_session }
      let(:dudes_data) { [] }

      before do
        stub(JSON).parse(invalid_session) \
          { raise JSON::ParserError.new('test') }
      end

      it 'recovers and returns empty string' do
        expect(sut.to_s).to eq('')
      end
    end

    context 'with malformed JSON string' do
      let(:session_data) { '{invalid json' }
      let(:dudes_data) { [] }

      it 'handles gracefully and returns empty string' do
        expect(sut.to_s).to eq('')
      end
    end
  end
end
