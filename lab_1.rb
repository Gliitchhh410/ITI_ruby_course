require 'json'
File_Name = 'books.json'


def load_books
    if File.exist?(File_Name)
        file_data = File.read(File_Name)
        return JSON.parse(file_data)
    else
        return []
    end
end

def save_books(books)
    File.write(File_Name, JSON.pretty_generate(books))
end


def list_books
    books = load_books
    if books.empty?
        puts "Library is empty??"
        return
    end

    sorted_books = books.sort_by { |book| book['isbn']}


    puts "\n ------------------- Books Sorted by ISBN --------------------"
    books.each do |book| 
        puts "Title: #{book['title']} | Author: #{book['author']} | ISBN: #{book['isbn']}"
    end
    puts "-------------------------------------------------"
end


def add_book(title, author, isbn, quantity=1)
    if title.empty? || author.empty? || isbn.empty?
        puts "Error: All fields (Title, Author, ISBN) are required and cannot be empty."
        return
    end
    books = load_books
    existing_book = books.find { |book| book['isbn'] == isbn}

    if existing_book
        existing_book['title'] = title
        existing_book['author'] = author
        existing_book['quantity'] += quantity
        puts "Book with ISBN #{isbn} already exists. Updated details."
    else 
        new_book = { 'title' => title, 'author' => author, 'isbn' => isbn, 'quantity' => quantity}
        books << new_book
        puts "Book '#{title}' added"
    end
    save_books(books)
end


def remove_book(isbn)
    if isbn.empty?
        puts "ISBN is required and cannot be empty."
        return
    end
    books = load_books
    updated_books = books.reject { |book| book['isbn'] == isbn}
    if books.length == updated_books.length
        puts "No book found with ISBN #{isbn}."
    else
        save_books(updated_books)
        puts "Book with ISBN #{isbn} removed."
    end
end


def book_matches?(book, query, search_type)
    field_key = search_type.to_s 
    book_field_value = book[field_key]
    return book_field_value.downcase.include?(query)
end


def search(query, search_type)
    if query.empty?
        puts "Search term cannott be empty"
        return
    end

    query = query.downcase # normalizing the query

    books = load_books

    results = books.select do |book|
        book_matches?(book, query, search_type)
    end

    if results.empty?
        puts "No books found matching your search."
    else
        puts "\n--- Search Results ---"
        results.each do |book|
            puts "Title: #{book['title']} | Author: #{book['author']} | ISBN: #{book['isbn']}"
        end
        puts "----------------------"
    end
end





def start_loop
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
            list_books
        when "2"
            print "Enter Title: "
            title = gets.chomp.strip
            print "Enter Author: "
            author = gets.chomp.strip
            print "Enter ISBN: "
            isbn = gets.chomp.strip
            print "Enter Quantity (Default is 1): "
            quantity = gets.chomp.strip.to_i
            add_book(title, author, isbn, quantity)
        when "3"
            print "Enter ISBN to remove: "
            isbn = gets.chomp.strip
            remove_book(isbn)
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
                search(query, :title)
            when "2"
                print "Enter author name: "
                query = gets.chomp.strip
                search(query, :author)
            when "3"
                print "Enter ISBN: "
                query = gets.chomp.strip
                search(query, :isbn)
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
