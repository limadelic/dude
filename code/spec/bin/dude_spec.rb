require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/cli'

describe 'bin/dude' do
  let(:bin) { File.expand_path('../../bin/dude', __dir__) }

  it 'prints a refusal on stderr and exits 1' do
    allow(Dude::Helpers::Cli).to receive(:start) do
      raise Dude::Refusal, 'that means more than one dude: name one'
    end

    expect do
      expect { load bin }.to raise_error(SystemExit) do |error|
        expect(error.status).to eq(1)
      end
    end.to output("failed: that means more than one dude: name one\n").to_stderr
  end

  it 'prints the refusal when warnings are off' do
    allow(Dude::Helpers::Cli).to receive(:start) do
      raise Dude::Refusal, 'that means more than one dude: name one'
    end
    verbose = $VERBOSE
    $VERBOSE = nil

    expect do
      expect { load bin }.to raise_error(SystemExit)
    end.to output("failed: that means more than one dude: name one\n").to_stderr
  ensure
    $VERBOSE = verbose
  end
end
