// 1. Top 5 frequently occurring comments
db.cleaned_reviews.aggregate([
  {
    $match: {
      content: {
        $type: "string",
        $nin: ["", "-"]
      }
    }
  },
  {
    $group: {
      _id: "$content",
      count: {
        $sum: 1
      }
    }
  },
  {
    $sort: {
      count: -1
    }
  },
  {
    $limit: 5
  },
  {
    $project: {
      _id: 0,
      comment: "$_id",
      count: "$count"
    }
  }
]);

// 2. All entries where the “content” field is less than 5 characters long
db.cleaned_reviews.aggregate([
  {
    $match: {
      content: { $type: "string" },
      $expr: {
        $lt: [{ $strLenCP: "$content" }, 5]
      }
    }
  }
]);

// 3. Average rating for each day (the result should be in timestamp type)
db.cleaned_reviews.aggregate([
  {
    $match: {
      at: {
        $type: "string",
        $ne: ""
      },
      score: {
        $type: "number"
      }
    }
  },
  {
    $group: {
      _id: {
        $dateTrunc: {
          date: {
            $toDate: "$at"
          },
          unit: "day"
        }
      },
      average_rating: {
        $avg: "$score"
      }
    }
  },
  {
    $sort: {
      _id: 1
    }
  },
  {
    $project: {
      _id: 0,
      date: "$_id",
      average_rating: {
        $round: ["$average_rating", 2]
      }
    }
  }
]);