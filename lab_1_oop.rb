require 'json'
class Book 
    attr_accessor :title, :author, :isbn, :quantity

    def initialize(title, author, isbn, quantity=1)
        @title = title
        @author = author
        @isbn = isbn
        @quantity = quantity
    end
end


class Library
    FILE_NAME = 'books.json'

    def initialize
        @books = load_books
    end

    def load_books
        if File.exist?(FILE_NAME)
            file_data = File.read(FILE_NAME)
            raw_hashes = JSON.parse(file_data)
            raw_hashes.map do |book|
                Book.new(book['title'], book['author'], book['isbn'], book['quantity'])
            end
        else
            []
        end
    end

    def save_books 
        raw_hashes = @books.map do |book|
            {
                'title' => book.title,
                'author' => book.author,
                'isbn' => book.isbn,
                'quantity' => book.quantity
            }
        end
        File.write(FILE_NAME, JSON.pretty_generate(raw_hashes))
    end

    def list_books 
        if @books.empty?
            puts "The library is currently empty."
            return
        end
        
        sorted_books = @books.sort_by { |book| book.isbn }
        puts "\n--- Current Library (Sorted by ISBN) ---"

        sorted_books.each do |book|
            puts "ISBN: #{book.isbn} | Title: #{book.title} | Author: #{book.author} | Qty: #{book.quantity}"
        end
        puts "------------------------------------------"

    end


    def add_book(title, author, isbn, quantity = 1)
        if title.empty? || author.empty? || isbn.empty?
        puts "Error: All fields (Title, Author, ISBN) are required."
        return
        end

        existing_book = @books.find { |book| book.isbn == isbn }

        if existing_book
        existing_book.title = title
        existing_book.author = author
        existing_book.quantity += quantity
        puts "ISBN #{isbn} already exists. Incremented quantity and updated details."
        else
        @books << Book.new(title, author, isbn, quantity)
        puts "Book '#{title}' added successfully!"
        end

        save_books
    end   

    def remove_book(isbn)
        if isbn.empty?
            puts "Error: ISBN cannot be empty."
            return
        end

        original_length = @books.length
        @books.reject! { |book| book.isbn == isbn }

        if @books.length == original_length
            puts "Error: No book found with ISBN #{isbn}."
        else
            save_books
            puts "Book with ISBN #{isbn} removed successfully."
        end
    end


def search(query, search_type)
    if query.empty?
      puts "Search term cannot be empty."
      return
    end

    query = query.downcase
    
    results = @books.select do |book|
      book.send(search_type).to_s.downcase.include?(query)
    end

    if results.empty?
      puts "No books found matching your search."
    else
      puts "\n--- Search Results ---"
      results.each do |book|
        puts "ISBN: #{book.isbn} | Title: #{book.title} | Author: #{book.author} | Qty: #{book.quantity}"
      end
      puts "----------------------"
    end
  end

end








def start_loop
  library = Library.new

  loop do
    puts "\n ------------------Book Shelf-------------------"
    puts "1. List all books"
    puts "2. Add a new book"
    puts "3. Remove a book by ISBN"
    puts "4. Search for a book"
    puts "5. Exit"
    print "Enter your choice (1-5): "

    choice = gets.chomp.strip

    case choice
    when "1"
      library.list_books
    when "2"
      print "Enter Title: "
      title = gets.chomp.strip
      print "Enter Author: "
      author = gets.chomp.strip
      print "Enter ISBN: "
      isbn = gets.chomp.strip
      print "Enter Quantity (Default is 1): "
      quantity_input = gets.chomp.strip
      quantity = quantity_input.empty? ? 1 : quantity_input.to_i
      
      library.add_book(title, author, isbn, quantity)
    when "3"
      print "Enter ISBN to remove: "
      isbn = gets.chomp.strip
      library.remove_book(isbn)
    when "4"
      puts "\nSearch Options:"
      puts "1. Search by Title"
      puts "2. Search by Author"
      puts "3. Search by ISBN"
      print "Choose search type (1-3): "
      type_choice = gets.chomp.strip
      
      case type_choice 
      when "1"
        print "Enter title keywords: "
        query = gets.chomp.strip
        library.search(query, :title)
      when "2"
        print "Enter author name: "
        query = gets.chomp.strip
        library.search(query, :author)
      when "3"
        print "Enter ISBN: "
        query = gets.chomp.strip
        library.search(query, :isbn)
      else
        puts "Invalid search type selected."
      end
    when "5"
      puts "Exiting application."
      break
    else
      puts "Invalid input! Please enter a number between 1 and 5."
    end
  end
end

start_loop

