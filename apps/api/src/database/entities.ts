import {
  Column,
  CreateDateColumn,
  Entity,
  PrimaryGeneratedColumn,
  UpdateDateColumn,
} from "typeorm";

@Entity({ name: "incidents" })
export class IncidentEntity {
  @PrimaryGeneratedColumn("uuid")
  id!: string;

  @Column()
  kind!: string;

  @Column()
  severity!: string;

  @Column({ type: "jsonb" })
  title!: Record<string, string>;

  @Column({ type: "jsonb" })
  description!: Record<string, string>;

  @Column({ type: "geometry", spatialFeatureType: "Point", srid: 4326 })
  location!: object;

  @Column({ default: "admin" })
  source!: string;

  @Column({ type: "jsonb" })
  impact!: Record<string, unknown>;

  @Column({ type: "timestamptz" })
  activeFrom!: Date;

  @Column({ type: "timestamptz", nullable: true })
  activeUntil?: Date;

  @CreateDateColumn({ type: "timestamptz" })
  createdAt!: Date;

  @UpdateDateColumn({ type: "timestamptz" })
  updatedAt!: Date;
}

@Entity({ name: "road_restrictions" })
export class RestrictionEntity {
  @PrimaryGeneratedColumn("uuid")
  id!: string;

  @Column()
  type!: string;

  @Column({ type: "jsonb" })
  title!: Record<string, string>;

  @Column({ type: "geometry", spatialFeatureType: "MultiLineString", srid: 4326 })
  geometry!: object;

  @Column({ default: true })
  active!: boolean;
}

@Entity({ name: "speed_limits" })
export class SpeedLimitEntity {
  @PrimaryGeneratedColumn("uuid")
  id!: string;

  @Column({ type: "geometry", spatialFeatureType: "MultiLineString", srid: 4326 })
  geometry!: object;

  @Column({ type: "int" })
  speedLimitKph!: number;

  @Column({ default: "provider" })
  source!: string;
}

@Entity({ name: "pois" })
export class PoiEntity {
  @PrimaryGeneratedColumn("uuid")
  id!: string;

  @Column()
  type!: string;

  @Column({ type: "jsonb" })
  name!: Record<string, string>;

  @Column()
  address!: string;

  @Column({ type: "geometry", spatialFeatureType: "Point", srid: 4326 })
  location!: object;

  @Column({ default: true })
  managedByAdmin!: boolean;
}

@Entity({ name: "trip_history" })
export class TripHistoryEntity {
  @PrimaryGeneratedColumn("uuid")
  id!: string;

  @Column()
  originLabel!: string;

  @Column({ type: "geometry", spatialFeatureType: "Point", srid: 4326 })
  originLocation!: object;

  @Column()
  destinationLabel!: string;

  @Column({ type: "geometry", spatialFeatureType: "Point", srid: 4326 })
  destinationLocation!: object;

  @Column({ type: "int" })
  durationSeconds!: number;

  @Column({ type: "float" })
  averageSpeedKph!: number;

  @Column({ type: "float" })
  distanceMeters!: number;

  @Column({ type: "timestamptz" })
  startedAt!: Date;

  @Column({ type: "timestamptz", nullable: true })
  completedAt?: Date;
}

