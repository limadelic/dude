require 'rbconfig'
require 'timeout'
require 'dude/guide/live'

RSpec.describe Dude::Guide::Live do
  include_context 'made-up home'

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
    Timeout.timeout(10) do
      out << (live.read || break) until out.match?(/guide=\S+\r?\n/)
    end

    expect(out).to include 'guide=none'
  ensure
    live&.stop
  end

  it 'gives the end code of a program that ended, and refuses after' do
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', 'exit 3'])
    live = described_class.new([24, 80])
    expect(live.code).to eq 3
    expect { live.type('a') }.to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 410 }
    expect { live.resize([30, 100]) }.to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 410 }
  ensure
    live&.stop
  end
end
