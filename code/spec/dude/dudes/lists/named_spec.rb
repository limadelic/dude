require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/named'
require_relative '../../../../lib/dude/dudes/parentage'
require_relative '../../../../lib/dude/grammar/sentence'

describe Dude::Dudes::Lists::Named do
  let(:rows) do
    {
      'oak' => { 'id' => 'o1', 'type' => 'core', 'dom' => 'plum' },
      'oak ⑂ gone' => {
        'id' => 'g1', 'parent' => 'oak', 'fork' => 'gone', 'dom' => 'plum',
        'removed' => true
      },
      'oak ⑂ live' => {
        'id' => 'l1', 'parent' => 'oak', 'fork' => 'live', 'dom' => 'plum'
      }
    }
  end
  let(:registry) do
    Struct.new(:known_rows, :parentage).new(
      rows, Dude::Dudes::Parentage.new(rows)
    )
  end

  def named(*words)
    described_class.new(Dude::Grammar::Sentence.new(words).terms, registry)
  end

  def refusal(*words)
    named(*words).refuse
  end

  it 'refuses a live fork named in full' do
    expect { refusal('@', 'oak ⑂ live', 'new', 'fork', 'feat') }
      .to raise_error(Dude::Refusal, 'failed: oak ⑂ live is a fork')
  end

  it 'refuses a removed fork named in full' do
    expect { refusal('@', 'oak ⑂ gone', 'new', 'fork', 'feat') }
      .to raise_error(Dude::Refusal, 'failed: oak ⑂ gone is a fork')
  end

  it 'refuses a fork named by suffix' do
    expect { refusal('fork', 'gone', 'new', 'fork', 'feat') }
      .to raise_error(Dude::Refusal, 'failed: oak ⑂ gone is a fork')
  end

  it 'does not refuse a plain dude' do
    expect { refusal('oak', 'new', 'fork', 'feat') }.not_to raise_error
  end

  it 'does not refuse a dom' do
    expect { refusal('dom', 'plum', 'new', 'fork', 'feat') }
      .not_to raise_error
  end

  it 'does not refuse a type' do
    expect { refusal('core', 'new', 'fork', 'feat') }.not_to raise_error
  end
end
