package com.ryanheise.audioservice;

public final class VolumeControlId {
    private VolumeControlId() {}

    public static void set(String id) {
        AudioService.setVolumeControlId(id);
    }
}
