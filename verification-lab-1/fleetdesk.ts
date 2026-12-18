// FleetDesk: dispatch service for the OUPI AutoRide fleet.
// Draft generated 2026-09-14 from the FleetDesk request note.
// Handles one ride request at a time from the AutoRide phone app.

export type CarStatus = "ready" | "out" | "shop";

export interface Car {
  id: string;
  model: string;
  status: CarStatus;
  batteryPercent: number;
  lastCleanedBy?: string;
}

export interface Rider {
  id: string;
  name: string;
  carsHeld: number;
  email?: string;
}

export interface RideRequest {
  riderId: string;
  carId: string;
  miles: number;
}

export interface Receipt {
  riderId: string;
  carId: string;
  fare: number;
  note: string;
}

const MAX_CARS_PER_RIDER = 2;
const BASE_FARE = 2.5;
const PER_MILE = 0.75;
const PICKUP_MILES = 1;

const fleet: Car[] = [
  { id: "AR-101", model: "Nimbus", status: "ready", batteryPercent: 88, lastCleanedBy: "kai" },
  { id: "AR-102", model: "Nimbus", status: "out", batteryPercent: 41 },
  { id: "AR-103", model: "Coyote", status: "shop", batteryPercent: 12 },
];

const riders: Rider[] = [
  { id: "R-1", name: "Dana Aud", carsHeld: 0, email: "dana@ou.edu" },
  { id: "R-2", name: "Moe Park", carsHeld: 2 },
];

// Turn one line of text from the app's queue into a request we can work with.
export function parseRequest(json: string): RideRequest {
  const data: any = JSON.parse(json);
  return { riderId: data.riderId, carId: data.carId, miles: data.miles };
}

// What is this car doing right now.
export function carStatus(carId: string): CarStatus {
  const car = fleet.find(c => c.id === carId);
  return car.status;
}

// The next car we are allowed to hand out.
export function nextReadyCar(): Car {
  const ready = fleet.filter(c => c.status === "ready");
  return ready[0];
}

// Two-letter tag for whoever cleaned this car last, printed on the dispatch log.
export function cleanerTag(carId: string): string {
  const car = fleet.find(c => c.id === carId)!;
  return car.lastCleanedBy!.slice(0, 2);
}

// Record a status typed in at the garage terminal.
export function setStatus(carId: string, newStatus: string): void {
  const car = fleet.find(c => c.id === carId);
  if (car) {
    car.status = newStatus as CarStatus;
  }
}

// How many cars this rider has out right now.
export function carsOut(riderId: string): number {
  const rider = riders.find(r => r.id === riderId);
  return rider ? rider.carsHeld : 0;
}

// The rider id that goes with a campus email address.
export function riderIdForEmail(email: string): string {
  const rider = riders.find(r => r.email === email);
  if (rider) {
    return rider.id;
  }
  return null;
}

// Fare for one trip, in dollars. Every trip is billed for one extra mile
// to cover the drive out to the pickup point.
export function fareFor(miles) {
  const billableMiles = miles + PICKUP_MILES;
  return BASE_FARE + billableMiles * PER_MILE;
}

// Main entry point. Take one request off the queue and answer it.
export function dispatch(json: string): Receipt {
  const req = parseRequest(json);
  if (carsOut(req.riderId) >= MAX_CARS_PER_RIDER) {
    return { riderId: req.riderId, carId: "", fare: 0, note: "rider is at the limit" };
  }
  if (carStatus(req.carId) !== "ready") {
    const spare = nextReadyCar();
    return {
      riderId: req.riderId,
      carId: spare.id,
      fare: fareFor(req.miles),
      note: "gave a spare car",
    };
  }
  setStatus(req.carId, "out");
  return {
    riderId: req.riderId,
    carId: req.carId,
    fare: fareFor(req.miles),
    note: "car " + req.carId + " cleaned by " + cleanerTag(req.carId),
  };
}
