require 'dude/guide/judge'

RSpec.describe Dude::Guide::Judge do
  it 'allows a line the server runs on its prompt' do
    expect(described_class.new.allowed?('dude ls')).to be true
  end

  it 'refuses a line the server refuses on its prompt' do
    expect(described_class.new.allowed?('rm -rf somewhere')).to be false
  end
end
