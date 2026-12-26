require 'dude/guide/start_mode'

RSpec.describe Dude::Guide::StartMode do
  include_context 'made-up home'

  let(:start) { described_class.new('walter', 'w', nil, nil) }

  before do
    allow_any_instance_of(Dude::Loops::Agents).to receive(:rows) { [] }
    allow(Dude::Dudes::StartFolder).to receive(:of).and_return(nil)
    allow(Dude::Dudes::ResumeFlags).to receive(:flags).and_return([])
  end

  it 'gives no respawn without a stopped session' do
    expect(start.respawn).to be_nil
  end

  it 'gives no respawn when the saved mode is the folder mode' do
    allow(start).to receive(:folder_mode).and_return('default')
    allow(start.route).to receive(:stopped).and_return({ 'sessionId' => 'x' })
    allow(Dude::Dudes::ResumeFlags).to receive(:job_flags)
      .and_return(['--permission-mode', 'default'])
    expect(start.respawn).to be_nil
  end
end
