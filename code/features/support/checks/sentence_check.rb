module SentenceCheck
  def sentence_check(table)
    wrong = table.hashes.reject { |row| reading(row['sentence']) == row }
    found = wrong.map { |row| reading(row['sentence']).values.join(' | ') }
    raise "Read as:\n#{found.join("\n")}" if wrong.any?
  end

  def reading(text)
    require_relative '../../../lib/dude/grammar/sentence'
    read = Dude::Grammar::Sentence.new(text.split)
    {
      'sentence' => text, 'filters' => read.filters.join(', '),
      'command' => read.command, 'words' => read.words.join(' ')
    }
  end
end
