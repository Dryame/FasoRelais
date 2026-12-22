package com.fasorelais.api.config;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

@Component
@ConfigurationProperties(prefix = "app.storage")
public class StorageProperties {
    private String pdfDir = "./uploads/pdf";

    public String getPdfDir() { return pdfDir; }
    public void setPdfDir(String pdfDir) { this.pdfDir = pdfDir; }
}
