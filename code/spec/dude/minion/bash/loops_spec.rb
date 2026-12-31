require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/minion/bash/loops'

module Dude
  describe Minion::Bash::Loops do
    let(:refused) { 'only the human changes a loop, in their own words' }

    def reason(command, log = {}, tool: 'Bash')
      reader = Object.new
      stub(reader).last { log }
      data = { 'tool_name' => tool, 'tool_input' => { 'command' => command } }
      described_class.new(data, reader).reason
    end

    def off(log = {}) = reason('dude loops 1 off', log)

    def said(text) = { plain: text, last: [:plain, text] }

    context 'with a stop of the loops' do
      it { expect(reason('dude loops 1 off')).to eq refused }
      it { expect(reason('dude finch loops 1 off')).to eq refused }
      it { expect(reason('dude loops finch 1 off')).to eq refused }
      it { expect(reason('cd /x && dude loops 1 off')).to eq refused }
      it { expect(reason('dude nags loops off')).to eq refused }
      it { expect(reason("bash -c 'dude loops 2 off'")).to eq refused }
      it { expect(reason('zsh -c "dude dune.sage loops rm 2"')).to eq refused }
      it { expect(reason('dude loops rm 1')).to eq refused }
      it { expect(reason('echo no loops && dude loops 1 off')).to eq refused }
      it { expect(reason('why=1 dude loops 1 off')).to eq refused }
      it { expect(reason('/usr/bin/dude loops 1 off')).to eq refused }
      it { expect(reason("cd /x && \\\ndude loops 1 off")).to eq refused }
      it { expect(reason('sh -o no -c "dude loops 1 off"')).to eq refused }
      it { expect(reason('eval "dude loops 1 off"')).to eq refused }
      it { expect(reason('dude loop 1 off')).to eq refused }
      it { expect(reason('dude loops dune.sage off')).to eq refused }
      it { expect(off(nil)).to eq refused }
      it { expect(off(said('why stop the loop?'))).to eq refused }
      it { expect(off(said('rake the sand'))).to eq refused }
    end

    context 'with a stop the human ordered' do
      let(:go) { said('stop the loop') }

      it { expect(off(said('stop the loop'))).to be_nil }
      it { expect(off({ last: [:loop, '5m rake'] })).to be_nil }
      it { expect(reason("bash -c 'dude loops 1 off'", go)).to be_nil }
      it { expect(reason('zsh -c "dude dune.sage loops rm 2"', go)).to be_nil }
      it { expect(reason('dude loops 2 off', said('stop loop 2'))).to be_nil }
    end

    context 'with a command that is not a stop' do
      it { expect(reason('dude loops')).to be_nil }
      it { expect(reason('dude finch loops')).to be_nil }
      it { expect(reason('dude loops && cut -f1 x')).to be_nil }
      it { expect(reason('dude loops; dude walter off')).to be_nil }
      it { expect(reason("echo 'dude loops 1 off'")).to be_nil }
      it { expect(reason('git commit -m "dude loops 1 off"')).to be_nil }
      it { expect(reason('grep "dude loops off" notes')).to be_nil }
      it { expect(reason('echo dude loops 1 off')).to be_nil }
      it { expect(reason('dude loops 1 off', tool: 'Read')).to be_nil }
      it { expect(reason(%(echo "sh -c 'dude loops 1 off'"))).to be_nil }
      it { expect(reason('dude set loop off')).to be_nil }
      it { expect(reason('sh b.sh && grep -c "dude loops off" n')).to be_nil }
      it { expect(reason('cat run.sh; grep -c "dude loops off" n')).to be_nil }
      it { expect(reason('dude dune.sage set loop off')).to be_nil }
    end
  end
end
