const MongoClient = require('mongodb').MongoClient;
const assert = require('assert');

// Connection URL
const url = 'mongodb://localhost:27017';

// Database Name
const dbName = 'test';

function addBooking(name, callback) {

  // Connect to MongoDB
  MongoClient.connect(url, function(err, client) {
    console.log("Connected successfully to server");
    const db = client.db(dbName);

    // Get into the "bookings" collection
    const collection = db.collection("bookings");

    // Insert the booking record
    collection.insert({ name: name }, function(err, doc) {
      console.log("Inserted record ", name);
      console.log(doc);
      client.close();

      // Callback to notify insert finished
      if (callback) {
        callback(doc);
      }
    });
  });
}

module.exports = addBooking;
