package com.dosemate.v2;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
public class DoseMateV2Application {

    public static void main(String[] args) {
        SpringApplication.run(DoseMateV2Application.class, args);
    }
}
