shared_examples 'the usage' do
  let(:text) { "Usage: dude FILTERS [COMMAND]\n" }

  def exit_status
    sut.call
    nil
  rescue SystemExit => error
    error.status
  end

  def quiet
    stderr = $stderr
    $stderr = StringIO.new
    yield
  ensure
    $stderr = stderr
  end

  it('prints the usage') { expect { exit_status }.to output(text).to_stderr }

  it('exits 1') { expect(quiet { exit_status }).to eq(1) }
end

shared_examples 'the name needed' do |verb|
  it 'says the verb needs a name to stderr and exits 1' do
    must_refuse("failed: #{verb} needs a name\n") { sut.call }
  end
end
