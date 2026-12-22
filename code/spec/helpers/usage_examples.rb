shared_examples 'the usage' do
  it 'prints the usage to stderr and exits 1' do
    expect do
      expect { sut.call }.to raise_error(SystemExit) do |error|
        expect(error.status).to eq(1)
      end
    end.to output("Usage: dude FILTERS [COMMAND]\n").to_stderr
  end
end

shared_examples 'the name needed' do |verb|
  it 'says the verb needs a name to stderr and exits 1' do
    expect do
      expect { sut.call }.to raise_error(SystemExit) do |error|
        expect(error.status).to eq(1)
      end
    end.to output("failed: #{verb} needs a name\n").to_stderr
  end
end
