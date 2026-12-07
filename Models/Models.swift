//
//  Models.swift
//  Here's Hingham!
//
//  Created by Cameron Conway on 4/24/25.
//

import Foundation
import SwiftData
import MapKit
import YouTubePlayerKit

enum SchemaV1: VersionedSchema {
  static var models: [any PersistentModel.Type] {
    [Place.self, Area.self, Tour.self, TourPlace.self]
  }
  
  static var versionIdentifier = Schema.Version(1, 0, 0)
  
  @Model
  final class Place: Codable, ObservableObject {
    enum CodingKeys: CodingKey {
      case documentID
      case address
      case archStyle
      case areaId
      case areaName
      case desc
      case estimatedValue
      case googleId
      case googleRating
      case googleReviews
      case googleUrl
      case hinghamRatings
      case hinghamReviews
      case hours
      case iconSize
      case imageCount
      case likes
      case locationLat
      case locationLng
      case lotSize
      case menuUrl
      case name
      case nickname
      case notes
      case phone
      case propertyLines
      case shortName
      case specialNotes
      case specials
      case squareFeet
      case type
      case website
      case yearBuilt
      case yelpCategory
      case yelpId
      case yelpRating
      case yelpReviews
      case yelpPrice
      case yelpUrl
      case instagram
      case videoUrl
    }
    
    var documentID = ""
    var address = ""
    var archStyle = ""
    var areaId = 0
    var areaName = ""
    var desc = ""
    var googleId = ""
    var googleRating = 0.0
    var googleReviews = 0
    var googleUrl = ""
    var hinghamRatings = ""
    var hinghamReviews = 0
    var hours = ""
    var iconSize = 0.0
    var imageCount = 0
    var likes = 0
    var locationLat = 0.0
    var locationLng = 0.0
    var menuUrl = ""
    @Attribute(.unique) var name = ""
    var nickname = ""
    var notes = ""
    var phone = ""
    var propertyLines = ""
    var shortName = ""
    var specials = ""
    var specialNotes = ""
    var type = 0
    var timestamp: Date
    var website = ""
    var yelpCategory = ""
    var yelpId = ""
    var yelpRating = 0.0
    var yelpReviews = 0
    var yelpPrice = ""
    var yelpUrl = ""
    var estimatedValue = ""
    var lotSize = 0.0
    var squareFeet = 0
    var yearBuilt = 0
    var instagram = ""
    var videoUrl = ""

    @Transient var sizeHeight: Double?
    @Transient var sizeWidth: Double?
    @Transient var hasSpecial = false
    @Transient var selected = false
    @Transient var hinghamReviewAverage: Double = 0
    
    var coordinates: CLLocationCoordinate2D {
      CLLocationCoordinate2D(latitude: locationLat, longitude: locationLng)
    }

    init() {
      self.timestamp = Date.now
    }
    
    init(timestamp: Date) {
      self.timestamp = timestamp
    }
    
    required init(from decoder: Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      self.documentID = try container.decode(String.self, forKey: .documentID)
      self.address = try container.decode(String.self, forKey: .address)
      self.areaId = try container.decode(Int.self, forKey: .areaId)
      self.areaName = try container.decode(String.self, forKey: .areaName)
      self.desc = try container.decode(String.self, forKey: .desc)
      self.googleId = try container.decode(String.self, forKey: .googleId)
      self.googleRating = try container.decode(Double.self, forKey: .googleRating)
      self.googleReviews = try container.decode(Int.self, forKey: .googleReviews)
      self.hinghamRatings = try container.decode(String.self, forKey: .hinghamRatings)
      self.hinghamReviews = try container.decode(Int.self, forKey: .hinghamReviews)
      self.hours = try container.decode(String.self, forKey: .hours)
      self.iconSize = try container.decode(CGFloat.self, forKey: .iconSize)
      self.imageCount = try container.decode(Int.self, forKey: .imageCount)
      self.likes = try container.decode(Int.self, forKey: .likes)
      self.locationLat = try container.decode(Double.self, forKey: .locationLat)
      self.locationLng = try container.decode(Double.self, forKey: .locationLng)
      self.menuUrl = try container.decode(String.self, forKey: .menuUrl)
      self.name = try container.decode(String.self, forKey: .name)
      self.nickname = try container.decode(String.self, forKey: .nickname)
      self.notes = try container.decode(String.self, forKey: .notes)
      self.phone = try container.decode(String.self, forKey: .phone)
      self.propertyLines = try container.decode(String.self, forKey: .propertyLines)
      self.shortName = try container.decode(String.self, forKey: .shortName)
      self.specials = try container.decode(String.self, forKey: .specials)
      self.specialNotes = try container.decode(String.self, forKey: .specialNotes)
      self.type = try container.decode(Int.self, forKey: .type)
      self.website = try container.decode(String.self, forKey: .website)
      self.yelpCategory = try container.decode(String.self, forKey: .yelpCategory)
      self.yelpId = try container.decode(String.self, forKey: .yelpId)
      self.yelpRating = try container.decode(Double.self, forKey: .yelpRating)
      self.yelpReviews = try container.decode(Int.self, forKey: .yelpReviews)
      self.yelpPrice = try container.decode(String.self, forKey: .yelpPrice)
      self.yelpUrl = try container.decode(String.self, forKey: .yelpUrl)
      self.archStyle = try container.decode(String.self, forKey: .archStyle)
      self.estimatedValue = try container.decode(String.self, forKey: .estimatedValue)
      self.lotSize = try container.decode(Double.self, forKey: .lotSize)
      self.squareFeet = try container.decode(Int.self, forKey: .squareFeet)
      self.yearBuilt = try container.decode(Int.self, forKey: .yearBuilt)
      self.instagram = try container.decode(String.self, forKey: .instagram)
      self.videoUrl = try container.decode(String.self, forKey: .videoUrl)
      self.timestamp = Date.now
    }
    
    func updateHinghamRating() {
      if hinghamRatings != "" {
        let ratings = hinghamRatings.components(separatedBy: ";")
        var ratingTotal = 0.0
        
        for rating in ratings {
          ratingTotal += Double(rating)!
        }
        
        let averageRating = ratingTotal / Double(ratings.count)
        
        if averageRating >= 1.0 && averageRating < 1.5 {
          hinghamReviewAverage = 1.0
        } else if averageRating >= 1.5 && averageRating < 2.0 {
          hinghamReviewAverage = 1.5
        } else if averageRating >= 2.0 && averageRating < 2.5 {
          hinghamReviewAverage = 2.0
        } else if averageRating >= 2.5 && averageRating < 3.0 {
          hinghamReviewAverage = 2.5
        } else if averageRating >= 3.0 && averageRating < 3.5 {
          hinghamReviewAverage = 3.0
        } else if averageRating >= 3.5 && averageRating < 4.0 {
          hinghamReviewAverage = 3.5
        } else if averageRating >= 4.0 && averageRating < 4.5 {
          hinghamReviewAverage = 4.0
        } else if averageRating >= 4.5 && averageRating < 5.0 {
          hinghamReviewAverage = 4.5
        } else {
          hinghamReviewAverage = 5.0
        }
      }
    }
    
    func encode(to encoder: Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(name, forKey: .name)
    }
  }

  @Model
  final class Area: Identifiable, Codable, Equatable {
    enum CodingKeys: CodingKey {
      case documentID
      case areaId
      case centerCoordinateLat
      case centerCoordinateLng
      case iconCoordinateLat
      case iconCoordinateLng
      case name
      case shortName
      case tilt
      case timestamp
      case wikiName
      case imageCount
      case desc
      case attributedDesc
      case videoUrl
    }
    var documentID = ""
    var areaId = -1
    var centerCoordinateLat = 0.0
    var centerCoordinateLng = 0.0
    var iconCoordinateLat = 0.0
    var iconCoordinateLng = 0.0
    @Attribute(.unique) var name = ""
    var shortName = ""
    var desc = ""
    var tilt = 0
    var timestamp: Date
    var wikiName = ""
    var imageCount = 0
    var videoUrl = ""
    var fontStyle = "<style>html { font-family: Helvetica, Arial, sans-serif; font-size: 16px; color: gray; } a:link { color: red; text-decoration: none; }</style>"
    var iconImage = "map.circle.fill"
    
    var centerCoordinates: CLLocationCoordinate2D {
      CLLocationCoordinate2D(latitude: centerCoordinateLat, longitude: centerCoordinateLng)
    }
    var coordinates: CLLocationCoordinate2D {
      CLLocationCoordinate2D(latitude: iconCoordinateLat, longitude: iconCoordinateLng)
    }
    
    @Transient var mapHeight = 0.0
    @Transient var mapY = 0.0
    @Transient var mapX = 0.0
    @Transient var specialCount = 0
    
    var hasBucketList: Bool {
      self.desc.contains("•")
    }

    @Relationship() var businesses: [SchemaV1.Place] = []
    
  
    required init(from decoder: Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      self.documentID = try container.decode(String.self, forKey: .documentID)
      self.areaId = try container.decode(Int.self, forKey: .areaId)
      self.desc = try container.decode(String.self, forKey: .desc)
      self.centerCoordinateLat = try container.decode(Double.self, forKey: .centerCoordinateLat)
      self.centerCoordinateLng = try container.decode(Double.self, forKey: .centerCoordinateLng)
      self.iconCoordinateLat = try container.decode(Double.self, forKey: .iconCoordinateLat)
      self.iconCoordinateLng = try container.decode(Double.self, forKey: .iconCoordinateLng)
      self.name = try container.decode(String.self, forKey: .name)
      self.shortName = try container.decode(String.self, forKey: .shortName)
      self.tilt = try container.decode(Int.self, forKey: .tilt)
      self.timestamp = Date.now
      self.imageCount = try container.decode(Int.self, forKey: .imageCount)
      self.videoUrl = try container.decode(String.self, forKey: .videoUrl)
    }
    
    init(areaId: Int, centerCoordinateLat: Double, centerCoordinateLng: Double, desc: String, iconCoordinateLat: Double, iconCoordinateLng: Double, name: String, shortName: String, tilt: Int) {
      self.areaId = areaId
      self.desc = desc
      self.centerCoordinateLat = centerCoordinateLat
      self.centerCoordinateLng = centerCoordinateLng
      self.iconCoordinateLat = iconCoordinateLat
      self.iconCoordinateLng = iconCoordinateLng
      self.name = name
      self.shortName = shortName
      self.tilt = tilt
      self.timestamp = Date.now
    }
    
    init() {
      self.timestamp = Date.now
    }
    
    func encode(to encoder: Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(name, forKey: .name)
    }
    
    static func == (lhs: Area, rhs: Area) -> Bool {
      lhs.id == rhs.id
    }
  }
    
  @Model
  final class Tour: Identifiable, Codable, Equatable {
    enum CodingKeys: CodingKey {
      case documentID
      case tourId
      case name
      case desc
    }
    var documentID = ""
    var tourId = -1
    var name = ""
    var desc = ""
    var timestamp: Date
    
    required init(from decoder: Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      self.documentID = try container.decode(String.self, forKey: .documentID)
      self.tourId = try container.decode(Int.self, forKey: .tourId)
      self.name = try container.decode(String.self, forKey: .name)
      self.desc = try container.decode(String.self, forKey: .desc)
      self.timestamp = Date.now
    }
    
    init() {
      self.timestamp = Date.now
    }
    
    func encode(to encoder: Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(name, forKey: .name)
    }
  }

  @Model
  final class TourPlace: Identifiable, Codable, Equatable {
    enum CodingKeys: CodingKey {
      case documentID
      case tourId
      case placeDocId
      case notes
      case name
    }
    var documentID = ""
    var tourId = -1
    var placeDocId = ""
    var name = ""
    var notes = ""
    var timestamp: Date
    
    init() {
      self.timestamp = Date.now
    }
    
    required init(from decoder: Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      self.documentID = try container.decode(String.self, forKey: .documentID)
      self.tourId = try container.decode(Int.self, forKey: .tourId)
      self.placeDocId = try container.decode(String.self, forKey: .placeDocId)
      self.name = try container.decode(String.self, forKey: .name)
      self.notes = try container.decode(String.self, forKey: .notes)
      self.timestamp = Date.now
    }
    
    func encode(to encoder: Encoder) throws {
    }
  }
  
  @Model
  final class Video: Identifiable, Codable, Equatable {
    enum CodingKeys: CodingKey {
      case documentID
      case name
      case youtubeId
    }
    var documentID = ""
    var name = ""
    var youtubeId = ""
    var timestamp: Date
    
    required init(from decoder: Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      self.documentID = try container.decode(String.self, forKey: .documentID)
      self.name = try container.decode(String.self, forKey: .name)
      self.youtubeId = try container.decode(String.self, forKey: .youtubeId)
      self.timestamp = Date.now
    }
    
    init() {
      self.timestamp = Date.now
    }
    
    func encode(to encoder: Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(name, forKey: .name)
    }
  }
    
  @Model
  final class Trail: Identifiable, Codable, Equatable {
    enum CodingKeys: CodingKey {
      case documentID
      case placeDocId
      case trailType
      case trailCoordinates
    }
    var documentID = ""
    var placeDocId = ""
    var trailCoordinates = ""
    var trailType = ""
    var timestamp: Date
    
    init() {
      self.timestamp = Date.now
    }
      
    required init(from decoder: Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      self.documentID = try container.decode(String.self, forKey: .documentID)
      self.placeDocId = try container.decode(String.self, forKey: .placeDocId)
      self.trailCoordinates = try container.decode(String.self, forKey: .trailCoordinates)
      self.trailType = try container.decode(String.self, forKey: .trailType)
      self.timestamp = Date.now
    }
    
    func encode(to encoder: Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(documentID, forKey: .documentID)
    }
  }
  
  @Model
  final class TrailPoint: Codable, Equatable {
    enum CodingKeys: CodingKey {
      case documentID
      case lat
      case lng
      case type
    }
    
    var documentID = ""
    var lat = 0.0
    var lng = 0.0
    var type = ""
    var timestamp: Date
    
    init() {
      self.timestamp = Date.now
    }
    
    required init(from decoder: Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      self.documentID = try container.decode(String.self, forKey: .documentID)
      self.lat = try container.decode(Double.self, forKey: .lat)
      self.lng = try container.decode(Double.self, forKey: .lng)
      self.type = try container.decode(String.self, forKey: .type)
      self.timestamp = Date.now
    }
    
    func encode(to encoder: Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(documentID, forKey: .documentID)
    }
  }
  
  @Model
  final class TrailCoordinate: Codable, Equatable {
    enum CodingKeys: CodingKey {
      case lat
      case lng
      case type
    }
    
    var lat = 0.0
    var lng = 0.0
    var type:String = ""
    var timestamp: Date
    
    required init(from decoder: Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      self.lat = try container.decode(Double.self, forKey: .lat)
      self.lng = try container.decode(Double.self, forKey: .lng)
      self.type = try container.decode(String.self, forKey: .type)
      self.timestamp = Date.now
    }
    
    init(lat: Double, lng: Double, type: String) {
      self.lat = lat
      self.lng = lng
      self.type = type
      self.timestamp = Date.now
    }
    
    func encode(to encoder: Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(lat, forKey: .lat)
    }
  }
  
  @Model
  final class HinghamTrivia: Codable, Equatable {
    enum CodingKeys: CodingKey {
      case answers
    }
    
    var answers:String = ""
    var timestamp: Date
    
    required init(from decoder: Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      self.answers = try container.decode(String.self, forKey: .answers)
      self.timestamp = Date.now
    }
    
    init(answers: String) {
      self.answers = answers
      self.timestamp = Date.now
    }
    
    func encode(to encoder: Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(answers, forKey: .answers)
    }
  }
  
  class MAParcelResponse: Codable, ObservableObject {
    enum CodingKeys: CodingKey {
      case type
      case features
    }
    
    var type = "FeatureCollection"
    var features = [MAParcelFeature()]

    required init(from decoder: Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      self.type = try container.decode(String.self, forKey: .type)
      self.features = try container.decode([MAParcelFeature].self, forKey: .features)
    }
    
    init() {
      
    }
    
    func encode(to encoder: Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(type, forKey: .type)
    }
  }
  
  class MAParcelFeature: Codable, ObservableObject {
    enum CodingKeys: CodingKey {
      case type
      case id
      case geometry
      case properties
    }
    
    var type = "Feature"
    var id = 0
    var geometry = MAParcelPolygon()
    var properties = Parcel()
    
    required init(from decoder: Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      self.id = try container.decode(Int.self, forKey: .id)
      self.geometry = try container.decode(MAParcelPolygon.self, forKey: .geometry)
      self.properties = try container.decode(Parcel.self, forKey: .properties)
    }
    
    init() {
      
    }
    
    func encode(to encoder: Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(id, forKey: .id )
    }
  }
  
  class MAParcelPolygon: Codable, ObservableObject {
    enum CodingKeys: CodingKey {
      case type
      case coordinates
    }
    
    var type = "Polygon"
    var coordinates = [[[0.0]]]
    
    required init(from decoder: Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      self.coordinates = try container.decode([[[Double]]].self, forKey: .coordinates)
    }
    
    init() {
      
    }
    
    func encode(to encoder: Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(type, forKey: .type)
    }
  }

  class Parcel: Codable, ObservableObject {
    
    enum CodingKeys: CodingKey {
      case OBJECTID
      case MAP_PAR_ID
      case LOC_ID
      case POLY_TYPE
      case MAP_NO
      case SOURCE
      case PLAN_ID
      case LAST_EDIT
      case BND_CHK
      case NO_MATCH
      case TOWN_ID
      case PROP_ID
      case BLDG_VAL
      case LAND_VAL
      case OTHER_VAL
      case TOTAL_VAL
      case FY
      case LOT_SIZE
      case LS_DATE
      case LS_PRICE
      case USE_CODE
      case SITE_ADDR
      case ADDR_NUM
      case FULL_STR
      case LOCATION
      case CITY
      case ZIP
      case OWNER1
      case OWN_ADDR
      case OWN_CITY
      case OWN_STATE
      case OWN_ZIP
      case OWN_CO
      case LS_BOOK
      case LS_PAGE
      case REG_ID
      case ZONING
      case YEAR_BUILT
      case BLD_AREA
      case UNITS
      case RES_AREA
      case STYLE
      case NUM_ROOMS
      case LOT_UNITS
      case STORIES
      case USE_DESC
      case TOWNID_UC
      case GlobalID
      case Shape__Area
      case Shape__Length
    }
    
    var OBJECTID = 0.0
    var MAP_PAR_ID:String?
    var LOC_ID = ""
    var POLY_TYPE = ""
    var MAP_NO = ""
    var SOURCE = ""
    var PLAN_ID:String?
    var LAST_EDIT = 0
    var BND_CHK:String?
    var NO_MATCH = ""
    var TOWN_ID = 0
    var PROP_ID = ""
    var BLDG_VAL = 0
    var LAND_VAL = 0
    var OTHER_VAL = 0
    var TOTAL_VAL = 0
    var FY = 0
    var LOT_SIZE = 0.0
    var LS_DATE:String?
    var LS_PRICE:Int?
    var USE_CODE = ""
    var SITE_ADDR = ""
    var ADDR_NUM:String?
    var FULL_STR = ""
    var LOCATION:String?
    var CITY = ""
    var ZIP:String?
    var OWNER1:String?
    var OWN_ADDR:String?
    var OWN_CITY:String?
    var OWN_STATE:String?
    var OWN_ZIP:String?
    var OWN_CO:String?
    var LS_BOOK = ""
    var LS_PAGE = ""
    var REG_ID:String?
    var ZONING:String?
    var YEAR_BUILT:Int?
    var BLD_AREA = 0
    var UNITS = 0
    var RES_AREA:Int?
    var STYLE:String?
    var NUM_ROOMS:Int?
    var LOT_UNITS = ""
    var STORIES:String?
    var USE_DESC = ""
    var TOWNID_UC = ""
    var GlobalID = ""
    var Shape__Area = 0.0
    var Shape__Length = 0.0
    
    required init(from decoder: Decoder) throws {
      let container = try decoder.container(keyedBy: CodingKeys.self)
      self.OBJECTID = try container.decode(Double.self, forKey: .OBJECTID)
      self.MAP_PAR_ID = try container.decodeIfPresent(String.self, forKey: .MAP_PAR_ID)
      self.LOC_ID = try container.decode(String.self, forKey: .LOC_ID)
      self.POLY_TYPE = try container.decode(String.self, forKey: .POLY_TYPE)
      self.MAP_NO = try container.decode(String.self, forKey: .MAP_NO)
      self.SOURCE = try container.decode(String.self, forKey: .SOURCE)
      self.PLAN_ID = try container.decodeIfPresent(String.self, forKey: .PLAN_ID)
      self.LAST_EDIT = try container.decode(Int.self, forKey: .LAST_EDIT)
      self.BND_CHK = try container.decodeIfPresent(String.self, forKey: .BND_CHK)
      self.NO_MATCH = try container.decode(String.self, forKey: .NO_MATCH)
      self.TOWN_ID = try container.decode(Int.self, forKey: .TOWN_ID)
      self.PROP_ID = try container.decode(String.self, forKey: .PROP_ID)
      self.BLDG_VAL = try container.decode(Int.self, forKey: .BLDG_VAL)
      self.LAND_VAL = try container.decode(Int.self, forKey: .LAND_VAL)
      self.OTHER_VAL = try container.decode(Int.self, forKey: .OTHER_VAL)
      self.TOTAL_VAL = try container.decode(Int.self, forKey: .TOTAL_VAL)
      self.FY = try container.decode(Int.self, forKey: .FY)
      self.LOT_SIZE = try container.decode(Double.self, forKey: .LOT_SIZE)
      self.LS_DATE = try container.decodeIfPresent(String.self, forKey: .LS_DATE)
      self.LS_PRICE = try container.decodeIfPresent(Int.self, forKey: .LS_PRICE)
      self.USE_CODE = try container.decode(String.self, forKey: .USE_CODE)
      self.SITE_ADDR = try container.decode(String.self, forKey: .SITE_ADDR)
      self.ADDR_NUM = try container.decodeIfPresent(String.self, forKey: .ADDR_NUM)
      self.FULL_STR = try container.decode(String.self, forKey: .FULL_STR)
      self.LOCATION = try container.decodeIfPresent(String.self, forKey: .LOCATION)
      self.CITY = try container.decode(String.self, forKey: .CITY)
      self.ZIP = try container.decodeIfPresent(String.self, forKey: .ZIP)
      self.OWNER1 = try container.decodeIfPresent(String.self, forKey: .OWNER1)
      self.OWN_ADDR = try container.decodeIfPresent(String.self, forKey: .OWN_ADDR)
      self.OWN_CITY = try container.decodeIfPresent(String.self, forKey: .OWN_CITY)
      self.OWN_STATE = try container.decodeIfPresent(String.self, forKey: .OWN_STATE)
      self.OWN_ZIP = try container.decodeIfPresent(String.self, forKey: .OWN_ZIP)
      self.OWN_CO = try container.decodeIfPresent(String.self, forKey: .OWN_CO)
      self.LS_BOOK = try container.decode(String.self, forKey: .LS_BOOK)
      self.LS_PAGE = try container.decode(String.self, forKey: .LS_PAGE)
      self.REG_ID = try container.decodeIfPresent(String.self, forKey: .REG_ID)
      self.ZONING = try container.decodeIfPresent(String.self, forKey: .ZONING)
      self.YEAR_BUILT = try container.decodeIfPresent(Int.self, forKey: .YEAR_BUILT)
      self.BLD_AREA = try container.decode(Int.self, forKey: .BLD_AREA)
      self.UNITS = try container.decode(Int.self, forKey: .UNITS)
      self.RES_AREA = try container.decodeIfPresent(Int.self, forKey: .RES_AREA)
      self.STYLE = try container.decodeIfPresent(String.self, forKey: .STYLE)
      self.NUM_ROOMS = try container.decodeIfPresent(Int.self, forKey: .NUM_ROOMS)
      self.STORIES = try container.decodeIfPresent(String.self, forKey: .STORIES)
      self.USE_DESC = try container.decode(String.self, forKey: .USE_DESC)
      self.TOWNID_UC = try container.decode(String.self, forKey: .TOWNID_UC)
      self.GlobalID = try container.decode(String.self, forKey: .GlobalID)
      self.Shape__Area = try container.decode(Double.self, forKey: .Shape__Area)
      self.Shape__Length = try container.decode(Double.self, forKey: .Shape__Length)
    }
    
    init() {
      
    }
    
    func encode(to encoder: Encoder) throws {
      var container = encoder.container(keyedBy: CodingKeys.self)
      try container.encode(OBJECTID, forKey: .OBJECTID)
    }
  }
}

func imageNameIfSpecialIsToday(special: String, showSpecial: Bool) -> String {
  if special != "" && showSpecial == true {
    if special.contains(",") {
      let dateFormatter = DateFormatter()
      dateFormatter.dateFormat = "MM/dd/yyyy"
      dateFormatter.locale = Locale(identifier: "en_US_POSIX")
      let parts = special.components(separatedBy: ",")
      let dates = parts[1].components(separatedBy: "-")
      
      if dates.count > 1 {
        let startDate = dateFormatter.date(from: dates[0])!
        let endDate = dateFormatter.date(from: dates[1])!
        if Calendar.current.compare(Date.now, to: startDate, toGranularity: .day) == .orderedAscending || Calendar.current.compare(Date.now, to: endDate, toGranularity: .day) == .orderedDescending {
          return ""
        } else {
          return parts[0]
        }
      } else if let singleDate:Date = dateFormatter.date(from: parts[1]) {
        if Calendar.current.isDate(Date.now, inSameDayAs: singleDate) {
          return parts[0]
        } else {
          return ""
        }
      } else {
        let specials = special.components(separatedBy: ",")
        if specials[1].contains("`") {
          let daysOfTheWeek = specials[1].components(separatedBy: "`")
          var foundDay = false

          daysOfTheWeek.forEach { day in
            if let dayNumber = Int(day) {
              if Date.now.dayNumberOfWeek() == dayNumber {
                foundDay = true
              }
            }
          }
          
          if foundDay == true {
            return specials[0]
          }
        }
        if let dayNumber = Int(specials[1]) {
          if Date.now.dayNumberOfWeek() != dayNumber {
            return ""
          } else {
            return specials[0]
          }
        } else {
          return parts[0]
        }
      }
    } else {
      return special
    }
  } else {
    return ""
  }
}
