require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/acts/color_command'

describe Dude::Helpers::Acts::ColorCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[idol fig.finch color green] }
  let(:registry) { Object.new }
  let(:targets) { Object.new }
  let(:selection) { Object.new }
  let(:calls) { [] }
  let(:dudes) do
    [
      Dude::Helpers::Target::MoveTarget.new('lark', 'l1', 'fig'),
      Dude::Helpers::Target::MoveTarget.new('finch', 'f1', 'fig')
    ]
  end
  let(:paints) { { 'l1' => true, 'f1' => true } }

  before do
    stub(Dude::Helpers::Target::Targets).new(words, registry) { targets }
    stub(targets).call { dudes }
    stub(Dude::Dudes::Paint).new do |id, color|
      calls << [:paint, id, color]
      painter(paints.fetch(id))
    end
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).call { calls << [:list] }
  end

  def painter(ok)
    Object.new.tap { |object| stub(object).call { ok } }
  end

  describe 'without a filter' do
    let(:words) { %w[color] }
    let(:job) { { sessionId: 'sid', resumeSessionId: nil, color: 'green' } }

    before do
      stub(ENV).[]('CLAUDE_CODE_SESSION_ID') { 'sid' }
      stub(Dude::Dudes::Paint).job_of('sid') { job }
    end

    it 'prints the color of the caller in that color' do
      expect { sut.call }.to output("  \e[30;42mgreen\e[0m\n").to_stdout
    end

    it 'paints nothing and lists nothing' do
      sut.call
      expect(calls).to eq([])
    end

    context 'when the caller has no color key' do
      let(:job) { { sessionId: 'sid', resumeSessionId: nil, color: nil } }

      it 'prints default' do
        expect { sut.call }.to output("  default\n").to_stdout
      end
    end

    context 'when the caller has no session' do
      let(:job) { nil }

      it 'aborts with no session' do
        expect_abort("failed: no session\n") { sut.call }
      end
    end

    context 'with a color' do
      let(:words) { %w[color red] }
      let(:paints) { { 'sid' => true } }

      it 'paints the caller only' do
        sut.call
        expect(calls).to eq([[:paint, 'sid', 'red']])
      end
    end
  end

  describe '#call' do
    it 'paints each dude of the set, then lists the set' do
      sut.call
      expect(calls)
        .to eq([[:paint, 'l1', 'green'], [:paint, 'f1', 'green'], [:list]])
    end

    context 'when a dude has no session before a good one' do
      let(:paints) { { 'l1' => false, 'f1' => true } }

      it 'names the dude and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: no session: lark\n").to_stdout
      end

      it 'still paints the good dude with the color, then lists the set' do
        expect { sut.call }.to raise_error(SystemExit)
        expect(calls)
          .to eq([[:paint, 'l1', 'green'], [:paint, 'f1', 'green'], [:list]])
      end
    end

    context 'when the set is empty' do
      let(:dudes) { [] }

      it 'paints nothing, then lists the set' do
        sut.call
        expect(calls).to eq([[:list]])
      end

      it 'does not exit' do
        expect { sut.call }.not_to raise_error
      end
    end
  end
end

describe Dude::Helpers::Acts::ColorCommand, 'when the set is everybody' do
  it 'refuses it before it paints anything' do
    expect { described_class.new(%w[ls color green], Object.new).call }
      .to raise_error(SystemExit)
  end
end

describe Dude::Helpers::Acts::ColorCommand, 'when the set takes -color' do
  include RR::DSL

  let(:words) { %w[ls -color color green] }
  let(:registry) { Object.new }

  before do
    stub(Dude::Helpers::Target::Targets).new(words, registry) do
      Struct.new(:call).new([])
    end
    stub(Dude::Helpers::Selection).new(words, registry) do
      Struct.new(:call).new(nil)
    end
  end

  it 'does not refuse the set' do
    expect { described_class.new(words, registry).call }.not_to raise_error
  end
end

describe Dude::Helpers::Acts::ColorCommand, 'bare color outside a session' do
  include RR::DSL

  let(:registry) { Object.new }
  let(:targets) { Object.new }
  let(:job) { { sessionId: 'sid', resumeSessionId: nil, color: 'green' } }
  let(:sut) { described_class.new(%w[color], registry) }

  before do
    stub(ENV).[]('CLAUDE_CODE_SESSION_ID') { nil }
    stub(targets).call do
      [Dude::Helpers::Target::MoveTarget.new('ann', 'sid', nil)]
    end
    stub(Dude::Dudes::Paint).job_of('sid') { job }
  end

  it 'reads the live holder and takes no removed dude over' do
    mock(Dude::Helpers::Target::Targets).new(
      Dude::Grammar::DefaultName::TARGET, registry, takeover: false
    ) { targets }
    dont_allow(Dude::Dudes::Aside).takeover

    expect { sut.call }.to output("  \e[30;42mgreen\e[0m\n").to_stdout
  end
end

describe Dude::Helpers::Acts::ColorCommand, 'a dude with no dom' do
  include RR::DSL

  let(:registry) { Object.new }
  let(:targets) { Object.new }
  let(:words) { %w[idol finch color green] }
  let(:sut) { described_class.new(words, registry) }

  before do
    stub(Dude::Helpers::Target::Targets).new(words, registry) { targets }
    stub(targets).call do
      [Dude::Helpers::Target::MoveTarget.new('finch', 'f1', nil)]
    end
    stub(Dude::Helpers::Selection).new(words, registry) do
      Struct.new(:call).new(nil)
    end
  end

  it 'paints the dude green' do
    painter = Object.new
    stub(painter).call { true }
    mock(Dude::Dudes::Paint).new('f1', 'green') { painter }
    sut.call
  end
end
