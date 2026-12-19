require_relative 'spec_helper'

describe SpawnGuard do
  it 'raises for a transcript scan before any process starts' do
    expect { Process.spawn('dude', 'transcript', 'scan', out: File::NULL) }
      .to raise_error(SpawnGuardError, /transcript scan/)
  end

  it 'lets a harmless spawn through with options' do
    pid = Process.spawn('true', out: File::NULL, err: File::NULL)
    expect(Process.wait2(pid).last).to be_success
  end
end
