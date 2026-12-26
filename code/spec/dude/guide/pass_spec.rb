require 'dude/guide/pass'

RSpec.describe Dude::Guide::Pass do
  let(:pass) { described_class.new(4321) }

  it 'makes a long random token' do
    expect(pass.token.size).to be >= 43
    expect(described_class.new(4321).token).not_to eq pass.token
  end

  it 'swaps the right token one time for a cookie' do
    cookie = pass.swap(pass.token)
    expect(cookie).to start_with 'dude_guide_4321='
    expect(cookie).to include 'HttpOnly', 'SameSite=Strict'
    expect(pass.swap(pass.token)).to be_nil
  end

  it 'refuses a wrong or missing token' do
    expect(pass.swap('nope')).to be_nil
    expect(pass.swap(nil)).to be_nil
  end

  it 'holds only the cookie that was swapped' do
    cookie = pass.swap(pass.token)[/\A[^;]+/]
    expect(pass.holds?(cookie)).to be true
    expect(pass.holds?("other=#{cookie.split('=', 2).last}")).to be false
    expect(pass.holds?(nil)).to be false
  end
end
