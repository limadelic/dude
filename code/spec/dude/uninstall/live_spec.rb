require_relative '../../spec_helper'
require 'dude/uninstall/live'

describe Dude::Uninstall::Live do
  it 'has no rows when claude is missing' do
    allow(Dude::Launch::Child).to receive(:capture3).and_raise(Errno::ENOENT)
    expect(described_class.rows).to be_nil
  end

  it 'has no rows when claude prints what is not JSON' do
    status = instance_double(Process::Status, success?: true)
    allow(Dude::Launch::Child).to receive(:capture3)
      .and_return(['{ nope', '', status])
    expect(described_class.rows).to be_nil
  end
end
