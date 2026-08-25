# frozen_string_literal: true
#
# Copyright:: Copyright (c) 2009-2026 Progress Software Corporation and/or its subsidiaries or affiliates. All Rights Reserved.
# License:: Apache License, Version 2.0
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

require "stringio" unless defined?(StringIO)
require_relative "../internal"

module ChefUtils
  module DSL
    module TrainHelpers
      include Internal

      #
      # These helpers prefer using train when available. If no transport connection is
      # present, they will attempt to load Train and create a local transport connection
      # so the same APIs work in local mode. If Train is not available they fall back
      # to the standard File/Dir APIs. This reduces differences between target and
      # local modes and avoids requiring a separate target_mode check.
      #

      # Train wrapper around File.exist? to make it local mode aware.
      #
      # @param filename filename to check
      # @return [Boolean] if it exists
      #
      def file_exist?(filename)
        conn = __transport_connection
        if conn.nil?
          begin
            require "train"
            if defined?(Train) && Train.respond_to?(:create)
              t = Train.create("local")
              conn = t.respond_to?(:connection) ? t.connection : nil
            end
          rescue LoadError
            # Train not available; fall back to File API below
          end
        end

        if conn
          conn.file(filename).exist?
        else
          File.exist?(filename)
        end
      end

      # XXX: modifications to the StringIO won't get written back
      # NOTE: experimental — creating a read-only StringIO for remote/local file content.
      # @api private
      #
      def file_open(*args, &block)
        if __transport_connection
          content = __transport_connection.file(args[0]).content
          string_io = StringIO.new content
          yield string_io if block_given?
          string_io
        else
          File.open(*args, &block)
        end
      end

      # Alias to easily convert IO.read / File.read to file_read
      def file_read(path)
        file_open(path).read
      end

      def file_directory?(path)
        if __transport_connection
          __transport_connection.file(filename).directory?
        else
          File.directory?(path)
        end
      end

      # Alias to easily convert Dir.exist to dir_exist
      def dir_exist?(path)
        file_directory?(path)
      end

      extend self
    end
  end
end
