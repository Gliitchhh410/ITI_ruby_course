class Book 
    attr_accessor :title, :author, :isbn, :quantity

    def initialize(title, author, isbn, quantity=1)
        @title = title
        @author = author
        @isbn = isbn
        @quantity = quantity
    end
end
