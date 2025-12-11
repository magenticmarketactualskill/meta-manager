# frozen_string_literal: true

require 'find'
require 'fileutils'

module MetaManager
  class Contractor
    MIRROR_PATH = '.meta-manager/mirror'

    def initialize
      @config = Config.load
    end

    def execute
      raise "Repository is already in CONTRACTED state" if @config.state == 'CONTRACTED'

      # Create mirror directory
      FileUtils.mkdir_p(MIRROR_PATH)

      metadata_files = find_metadata_files
      
      if metadata_files.empty?
        puts "No metadata files found to contract"
      else
        metadata_files.each do |expanded_path|
          contracted_path = PathConverter.to_contracted(expanded_path)
          move_file(expanded_path, contracted_path)
        end
        puts "Contracted #{metadata_files.size} metadata file(s)"
      end

      # Clean up empty .meta-manager directories
      cleanup_empty_meta_directories

      @config.update_state('CONTRACTED')
    end

    private

    def find_metadata_files
      files = []
      Find.find('.') do |path|
        # Skip the root .meta-manager directory
        if path == './.meta-manager'
          Find.prune
          next
        end

        # Find .meta-manager directories in the project
        if File.basename(path) == '.meta-manager' && path != './.meta-manager'
          # Search for metadata files in this directory
          Find.find(path) do |meta_path|
            files << meta_path if File.file?(meta_path) && meta_path.end_with?('.json.ld')
          end
          Find.prune
        end
      end
      files
    end

    def move_file(source, destination)
      # Create destination directory if it doesn't exist
      dest_dir = File.dirname(destination)
      FileUtils.mkdir_p(dest_dir)

      # Move the file
      FileUtils.mv(source, destination, verbose: false)
    rescue Errno::EACCES => e
      raise "Permission denied: #{e.message}"
    rescue => e
      raise "Failed to move #{source} to #{destination}: #{e.message}"
    end

    def cleanup_empty_meta_directories
      # Collect directories to remove (we can't remove while iterating)
      dirs_to_remove = []
      
      Find.find('.') do |path|
        next if path == './.meta-manager'
        
        if File.directory?(path) && File.basename(path) == '.meta-manager'
          dirs_to_remove << path
          Find.prune
        end
      end
      
      # Remove empty .meta-manager directories
      dirs_to_remove.each do |dir|
        begin
          # Remove all empty subdirectories first
          Find.find(dir) do |subpath|
            if File.directory?(subpath) && subpath != dir
              begin
                Dir.rmdir(subpath) if Dir.empty?(subpath)
              rescue Errno::ENOTEMPTY, Errno::ENOENT
                # Directory not empty or already removed, skip
              end
            end
          end
          
          # Now try to remove the .meta-manager directory itself
          FileUtils.rm_rf(dir) if Dir.exist?(dir) && Dir.empty?(dir)
        rescue => e
          # If we can't remove it, that's okay
        end
      end
    end
  end
end
