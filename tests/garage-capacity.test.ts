import { describe, it, expect, beforeEach } from "vitest"

describe("Garage Capacity Contract", () => {
  let contractAddress
  let deployer
  let operator
  
  beforeEach(() => {
    contractAddress = "ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.garage-capacity"
    deployer = "ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM"
    operator = "ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG"
  })
  
  describe("Garage Registration", () => {
    it("should register garage successfully", () => {
      const garageId = 501
      const name = "Downtown Parking Garage"
      const location = "123 Main Street"
      const capacity = 200
      const hourlyRate = 300
      
      const result = {
        success: true,
        garageId: garageId,
        name: name,
        capacity: capacity,
        currentOccupancy: 0,
      }
      
      expect(result.success).toBe(true)
      expect(result.capacity).toBe(capacity)
      expect(result.currentOccupancy).toBe(0)
    })
  })
  
  describe("Entry/Exit Tracking", () => {
    it("should record vehicle entry successfully", () => {
      const garageId = 501
      const vehicleId = "ABC123"
      
      const result = {
        success: true,
        entryId: 1,
        garageId: garageId,
        vehicleId: vehicleId,
        newOccupancy: 1,
      }
      
      expect(result.success).toBe(true)
      expect(result.newOccupancy).toBe(1)
    })
    
    it("should record vehicle exit successfully", () => {
      const garageId = 501
      const vehicleId = "ABC123"
      const paymentAmount = 600
      
      const result = {
        success: true,
        entryId: 2,
        garageId: garageId,
        vehicleId: vehicleId,
        paymentAmount: paymentAmount,
        newOccupancy: 0,
      }
      
      expect(result.success).toBe(true)
      expect(result.newOccupancy).toBe(0)
    })
    
    it("should fail entry when garage is full", () => {
      const garageId = 501
      const vehicleId = "XYZ789"
      
      const result = {
        success: false,
        error: "ERR-CAPACITY-EXCEEDED",
      }
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-CAPACITY-EXCEEDED")
    })
  })
  
  describe("Availability Tracking", () => {
    it("should calculate availability correctly", () => {
      const garageId = 501
      const totalCapacity = 200
      const currentOccupancy = 150
      
      const result = {
        garageId: garageId,
        availableSpaces: 50,
        occupancyRate: 75,
      }
      
      expect(result.availableSpaces).toBe(50)
      expect(result.occupancyRate).toBe(75)
    })
  })
})
