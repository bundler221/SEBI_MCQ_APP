import os

def combine_dart_files(root_dir='lib', output_file='all_files.txt'):
    """
    Combines all .dart files from lib folder into a single text file
    """
    with open(output_file, 'w', encoding='utf-8') as outfile:
        # Walk through all directories and files
        for dirpath, dirnames, filenames in os.walk(root_dir):
            # Sort for consistent ordering
            filenames.sort()
            
            for filename in filenames:
                # Only process .dart files
                if filename.endswith('.dart'):
                    filepath = os.path.join(dirpath, filename)
                    relative_path = os.path.relpath(filepath, root_dir)
                    
                    try:
                        with open(filepath, 'r', encoding='utf-8') as infile:
                            content = infile.read()
                            
                        # Write file header
                        outfile.write('=' * 80 + '\n')
                        outfile.write(f'FILE: {relative_path}\n')
                        outfile.write('=' * 80 + '\n\n')
                        
                        # Write file content
                        outfile.write(content)
                        outfile.write('\n\n')
                        
                        print(f'✓ Added: {relative_path}')
                    
                    except Exception as e:
                        print(f'✗ Error reading {relative_path}: {e}')
    
    print(f'\n✅ All files combined into: {output_file}')

if __name__ == '__main__':
    # Run from your flutter_app directory
    combine_dart_files('lib', 'all_dart_files.txt')
