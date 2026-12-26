require 'timeout'
require 'uri'
require_relative 'reject'

module Dude
  module Guide
    class Request
      HEAD = 16_384
      LINES = 100
      BODY = 4096
      BODIES = { '/keys' => 65_536 }
      WAIT = 10

      attr_reader :verb, :path

      def initialize(io)
        @io = io
        lines = wait { head }
        @verb, @path, @query = target(lines.shift.to_s)
        @headers = fields(lines)
      end

      def [](name) = @headers[name]

      def query = decode(@query.to_s)

      def form = @form ||= decode(body)

      private

      def target(line)
        verb, address = line.split
        raise Reject, 400 unless address

        [verb, *address.split('?', 2)]
      end

      def head
        text = +''
        text << line(HEAD - text.bytesize) until text.end_with?("\r\n\r\n")
        lines = text.lines.map(&:strip).reject(&:empty?)
        raise Reject, 431 if lines.size > LINES

        lines
      end

      def line(room)
        raise Reject, 431 unless room.positive?

        @io.gets("\n", room) || raise(Reject, 400)
      end

      def fields(lines)
        pairs = lines.map { |line| line.split(':', 2) }
        raise Reject, 400 if pairs.any? { |pair| pair.size < 2 }

        names(pairs).zip(pairs.map { |_, value| value.strip }).to_h
      end

      def names(pairs)
        list = pairs.map { |name, _| name.downcase }
        raise Reject, 400 if list.uniq! || list.include?('transfer-encoding')

        list
      end

      def body
        size = length_of
        text = wait { @io.read(size) }
        raise Reject, 400 unless text.to_s.bytesize == size

        text
      end

      def length_of
        size = Integer(self['content-length'], 10, exception: false)
        raise Reject, 411 unless size
        raise Reject, 413 unless size.between?(0, BODIES.fetch(path, BODY))

        size
      end

      def wait
        Timeout.timeout(WAIT) { yield }
      rescue Timeout::Error
        raise Reject, 408
      end

      def decode(text)
        URI.decode_www_form(text).to_h
      rescue ArgumentError
        raise Reject, 400
      end
    end
  end
end
