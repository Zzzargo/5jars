package com.zargo.fivejars.spring_server.features.jars.models;

import com.zargo.fivejars.spring_server.features.jars.dtos.JarResponse;
import com.zargo.fivejars.spring_server.features.users.models.User;
import jakarta.persistence.*;
import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import lombok.*;
import org.hibernate.annotations.DynamicInsert;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "jars")
@Getter @NoArgsConstructor @AllArgsConstructor @Builder
@DynamicInsert
public class Jar {
    @Id
    @GeneratedValue
    @Column(columnDefinition = "uuid", nullable = false, updatable = false)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)  // This will not load the user data if not specified explicitly
    @JoinColumn(name = "owner_id", nullable = false)
    private User owner;

    @Column(nullable = false, length = 100)
    @Setter
    private String name;

    @Setter
    private String description;

    // A fraction, not a percentage: 0.1250 means 12.5%
    @DecimalMin("0")
    @DecimalMax("1")
    @Column(precision = 5, scale = 4, nullable = false)
    @Setter
    private BigDecimal coefficient;

    @Column(precision = 15, scale = 2, nullable = false)
    @Setter
    private BigDecimal balance;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    @Setter
    private JarColor color;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;

    // Null unless the jar was deleted. Deleted jars are hidden instead of erased, to keep their transactions
    @Column(name = "deleted_at")
    @Setter
    private Instant deletedAt;

    public static JarResponse toResponse(final Jar jar) {
        return new JarResponse(
                jar.getId(),
                jar.getName(),
                jar.getDescription(),
                jar.getBalance(),
                jar.getCoefficient(),
                jar.getColor(),
                jar.getCreatedAt()
        );
    }
}