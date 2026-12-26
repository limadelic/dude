require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/job_id'

describe Dude::Dudes::JobId do
  include RR::DSL

  let(:folder) { '/fixture/dom/fig' }
  let(:job) { '1a2b3c4d' }
  let(:argv) do
    ['--bg', '--name', 'robin', 'Say your name and your job in one line.']
  end
  let(:out) { "backgrounded · #{job} · robin\n" }

  it 'gives the id of the job that claude backgrounded' do
    mock(Dude::Dudes::Claude).start(*argv, chdir: folder) { out }
    expect(described_class.launch(*argv, chdir: folder)).to eq job
  end

  context 'when claude gives no job id' do
    let(:out) { "no job here\n" }

    before { stub(Dude::Dudes::Claude).start(*argv, chdir: folder) { out } }

    it 'raises that claude gave no job id' do
      expect { described_class.launch(*argv, chdir: folder) }
        .to raise_error(Dude::Dudes::Claude::Failed, 'claude gave no job id')
    end
  end
end
