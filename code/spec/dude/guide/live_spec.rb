require 'rbconfig'
require 'timeout'
require 'dude/guide/live'
require_relative '../../helpers/bound'

RSpec.describe Dude::Guide::Live do
  include_context 'made-up home'
  include Bound

  around do |example|
    ENV['DUDE_GUIDE'] = 'parent'
    example.run
  ensure
    ENV.delete('DUDE_GUIDE')
  end

  let(:env_script) { 'puts "guide=#{ENV.fetch("DUDE_GUIDE", "none")}"' }

  it 'does not give the child DUDE_GUIDE, even when the guide has it' do
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', env_script])
    live = described_class.new([24, 80])
    out = +''
    within(10) do
      out << (live.read || break) until out.match?(/guide=\S+\r?\n/)
    end

    expect(out).to include 'guide=none'
  ensure
    end_run(live)
  end

  it 'lets the timer end quiet when stop closes the pty first' do
    threads = []
    allow(Thread).to receive(:new).and_wrap_original do |make, &block|
      make.call(&block).tap { threads << _1 }
    end
    stub_const('Dude::Guide::Run::DUDE', ['sleep', '60'])
    live = described_class.new([24, 80])
    live.instance_variable_get(:@keys).close
    expect { within(5) { threads.each(&:join) } }.not_to raise_error
  ensure
    end_run(live)
  end

  it 'gives the end code of a program that ended, and refuses after' do
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', 'exit 3'])
    live = described_class.new([24, 80])
    expect(within(5) { live.code }).to eq 3
    expect { live.type('a') }.to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 410 }
    expect { live.resize([30, 100]) }.to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 410 }
  ensure
    end_run(live)
  end
end
