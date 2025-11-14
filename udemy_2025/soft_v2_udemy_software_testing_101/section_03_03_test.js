const MongoClient = require('mongodb').MongoClient;
const assert = require('assert');
const addBooking = require('./index.js');

// Connection URL
const url = 'mongodb://localhost:27017';

// Database Name
const dbName = 'test';

// Generate a random booking name
const randomNumber = Math.random() * 1000;
const bookingName = "Booking " + randomNumber;

console.log('Inserting booking with name "' + bookingName + '"');

// Add a booking
addBooking(bookingName, function(doc) {

  // After adding record to DB and check if the booking exists
  MongoClient.connect(url, function(err, client) {
    console.log("Connected successfully to server");
    const db = client.db(dbName);

    // Get into the "bookings" collection
    const collection = db.collection("bookings");

    // Find booking with the random name generated above
    collection.find({ name: bookingName }).toArray(function(err, docs) {
      console.log("Found the following records ", docs);
      assert.equal(docs.length, 1);
      assert.equal(docs[0].name, bookingName);
      client.close();
    });
  });
});
