package com.agrilink;

import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.agrilink.auth.api.LoginRequest;
import com.agrilink.auth.api.RegisterRequest;
import com.agrilink.auth.domain.Role;
import com.agrilink.auth.domain.Sex;
import com.agrilink.auth.domain.User;
import com.agrilink.auth.repository.UserRepository;
import com.agrilink.auth.service.AuthService;
import com.agrilink.catalog.domain.Category;
import com.agrilink.catalog.domain.Unit;
import com.agrilink.catalog.repository.CategoryRepository;
import com.agrilink.catalog.repository.UnitRepository;
import com.agrilink.product.api.ProductRequest;
import com.agrilink.product.service.ProductService;
import com.agrilink.profile.api.BuyerProfileRequest;
import com.agrilink.profile.api.FarmerProfileRequest;
import com.agrilink.profile.service.ProfileService;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.UUID;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class GuestAndRoleAccessTests {
    @Autowired MockMvc mvc;
    @Autowired AuthService auth;
    @Autowired UserRepository users;
    @Autowired PasswordEncoder passwordEncoder;
    @Autowired CategoryRepository categories;
    @Autowired UnitRepository units;
    @Autowired ProductService products;
    @Autowired ProfileService profiles;

    @Test
    void guestCanBrowsePublicMarketplaceWithoutExposingPrivateData() throws Exception {
        String farmerEmail = "public-grower@kaksekar.test";
        String buyerEmail = "private-buyer@kaksekar.test";
        String password = "test-password-123";

        auth.register(
                new RegisterRequest(
                        farmerEmail,
                        password,
                        Role.FARMER,
                        "Sreyleak Chan",
                        LocalDate.of(1992, 4, 15),
                        Sex.FEMALE));
        auth.register(
                new RegisterRequest(
                        buyerEmail,
                        password,
                        Role.BUYER,
                        "Sokha Meas",
                        LocalDate.of(1995, 8, 20),
                        Sex.MALE));

        User farmer = users.findByEmailIgnoreCase(farmerEmail).orElseThrow();
        User buyer = users.findByEmailIgnoreCase(buyerEmail).orElseThrow();
        profiles.farmer(farmerEmail, new FarmerProfileRequest("Sreyleak Farm", "Kandal"));
        profiles.buyer(buyerEmail, new BuyerProfileRequest("Sokha Kitchen", "Restaurant"));

        Category activeCategory = categories.save(new Category("បន្លែ", "Vegetables"));
        Category inactiveCategory = new Category("លាក់", "HiddenCategory");
        inactiveCategory.setActive(false);
        categories.save(inactiveCategory);
        units.save(new Unit("kg", "គីឡូក្រាម"));

        var activeListing =
                products.create(
                        farmerEmail,
                        new ProductRequest(
                                "Vine tomatoes",
                                new BigDecimal("1.50"),
                                "USD",
                                new BigDecimal("25")));
        var closedListing =
                products.create(
                        farmerEmail,
                        new ProductRequest(
                                "Closed harvest",
                                new BigDecimal("3.00"),
                                "USD",
                                new BigDecimal("10")));
        products.close(closedListing.id(), farmerEmail);

        // Guest can browse public listings with safe DTO fields and NO private PII
        mvc.perform(get("/listings").param("category", activeCategory.getNameEn()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.content.length()").value(1))
                .andExpect(jsonPath("$.content[0].id").value(activeListing.id().toString()))
                .andExpect(jsonPath("$.content[0].title").value("Vine tomatoes"))
                .andExpect(jsonPath("$.content[0].farmerId").value(farmer.getId().toString()))
                .andExpect(jsonPath("$.content[0].farmerName").value("Sreyleak Farm"))
                .andExpect(jsonPath("$.content[0].location").value("Kandal"))
                .andExpect(jsonPath("$.content[0].farmerEmail").doesNotExist())
                .andExpect(content().string(not(containsString(farmerEmail))))
                .andExpect(content().string(not(containsString("1992-04-15"))))
                .andExpect(content().string(not(containsString("Closed harvest"))));

        // Guest can view active listing detail and images, but not closed listing
        mvc.perform(get("/listings/{id}", activeListing.id()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.farmerName").value("Sreyleak Farm"))
                .andExpect(jsonPath("$.location").value("Kandal"))
                .andExpect(jsonPath("$.farmerEmail").doesNotExist())
                .andExpect(content().string(not(containsString(farmerEmail))));

        mvc.perform(get("/listings/{id}/images", activeListing.id())).andExpect(status().isOk());
        mvc.perform(get("/listings/{id}", closedListing.id())).andExpect(status().isNotFound());
        mvc.perform(get("/listings/{id}/images", closedListing.id()))
                .andExpect(status().isNotFound());

        // Guest sees only active catalog categories even if active=false is supplied
        mvc.perform(get("/catalog/categories").param("active", "false"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[*].nameEn", hasItem("Vegetables")))
                .andExpect(jsonPath("$[*].nameEn", not(hasItem("HiddenCategory"))));
        mvc.perform(get("/catalog/units")).andExpect(status().isOk());

        // Guest can view public farmer profile with active listings and NO email/PII
        mvc.perform(get("/profiles/farmer/{userId}", farmer.getId()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.userId").value(farmer.getId().toString()))
                .andExpect(jsonPath("$.farmName").value("Sreyleak Farm"))
                .andExpect(jsonPath("$.location").value("Kandal"))
                .andExpect(jsonPath("$.email").doesNotExist())
                .andExpect(jsonPath("$.activeListings.length()").value(1))
                .andExpect(jsonPath("$.activeListings[0].title").value("Vine tomatoes"))
                .andExpect(content().string(not(containsString(farmerEmail))))
                .andExpect(content().string(not(containsString("Closed harvest"))));

        // Non-farmer UUID on farmer profile endpoint returns 404
        mvc.perform(get("/profiles/farmer/{userId}", buyer.getId()))
                .andExpect(status().isNotFound());

        // Guest is blocked (401) from all private & mutation endpoints
        mvc.perform(get("/listings/mine")).andExpect(status().isUnauthorized());
        mvc.perform(
                        post("/listings")
                                .contentType(MediaType.APPLICATION_JSON)
                                .content(
                                        """
                                        {"title":"X","price":1,"currency":"USD","availableQty":1}
                                        """))
                .andExpect(status().isUnauthorized());
        mvc.perform(get("/orders")).andExpect(status().isUnauthorized());
        mvc.perform(
                        post("/orders")
                                .contentType(MediaType.APPLICATION_JSON)
                                .content(
                                        """
                                        {"productId":"%s","quantity":1}
                                        """
                                                .formatted(activeListing.id())))
                .andExpect(status().isUnauthorized());
        mvc.perform(get("/users/me")).andExpect(status().isUnauthorized());
        mvc.perform(get("/profiles/buyer/{userId}", buyer.getId()))
                .andExpect(status().isUnauthorized());
        mvc.perform(get("/farmer/sales")).andExpect(status().isUnauthorized());
        mvc.perform(
                        post("/reports")
                                .contentType(MediaType.APPLICATION_JSON)
                                .content("{\"reason\":\"test\"}"))
                .andExpect(status().isUnauthorized());
        mvc.perform(get("/admin/dashboard")).andExpect(status().isUnauthorized());
        mvc.perform(get("/admin/users")).andExpect(status().isUnauthorized());
        mvc.perform(get("/admin/listings")).andExpect(status().isUnauthorized());
        mvc.perform(get("/admin/orders")).andExpect(status().isUnauthorized());
        mvc.perform(get("/admin/reports")).andExpect(status().isUnauthorized());
    }

    @Test
    void buyerFarmerAndAdminAuthorizationAndOwnershipAreEnforced() throws Exception {
        String password = "test-password-123";
        String farmer1Email = "farmer1-rbac@kaksekar.test";
        String farmer2Email = "farmer2-rbac@kaksekar.test";
        String buyer1Email = "buyer1-rbac@kaksekar.test";
        String buyer2Email = "buyer2-rbac@kaksekar.test";
        String adminEmail = "admin-rbac@kaksekar.test";

        var farmer1Token =
                auth.register(
                                new RegisterRequest(
                                        farmer1Email,
                                        password,
                                        Role.FARMER,
                                        "Farmer One",
                                        null,
                                        null))
                        .accessToken();
        var farmer2Token =
                auth.register(
                                new RegisterRequest(
                                        farmer2Email,
                                        password,
                                        Role.FARMER,
                                        "Farmer Two",
                                        null,
                                        null))
                        .accessToken();
        var buyer1Token =
                auth.register(
                                new RegisterRequest(
                                        buyer1Email,
                                        password,
                                        Role.BUYER,
                                        "Buyer One",
                                        null,
                                        null))
                        .accessToken();
        var buyer2Token =
                auth.register(
                                new RegisterRequest(
                                        buyer2Email,
                                        password,
                                        Role.BUYER,
                                        "Buyer Two",
                                        null,
                                        null))
                        .accessToken();

        // Public ADMIN registration is strictly rejected
        mvc.perform(
                        post("/auth/register")
                                .contentType(MediaType.APPLICATION_JSON)
                                .content(
                                        """
                                        {"email":"rogue-admin@kaksekar.test","password":"test-password-123","role":"ADMIN","fullName":"Rogue Admin"}
                                        """))
                .andExpect(status().isForbidden());

        // Seed an admin account directly in DB and log in to get a valid JWT
        users.save(
                new User(
                        adminEmail,
                        passwordEncoder.encode(password),
                        Role.ADMIN,
                        "Platform Admin",
                        null,
                        null));
        var adminToken = auth.login(new LoginRequest(adminEmail, password)).accessToken();

        User buyer1 = users.findByEmailIgnoreCase(buyer1Email).orElseThrow();
        User buyer2 = users.findByEmailIgnoreCase(buyer2Email).orElseThrow();
        profiles.buyer(buyer1Email, new BuyerProfileRequest("Buyer One", "Retail"));
        profiles.buyer(buyer2Email, new BuyerProfileRequest("Buyer Two", "Wholesale"));

        categories.save(new Category("ផ្លែឈើ", "Fruit"));
        Category inactiveCat = new Category("បិទ", "ArchivedFruit");
        inactiveCat.setActive(false);
        categories.save(inactiveCat);
        units.save(new Unit("kg", "គីឡូក្រាម"));

        var listing =
                products.create(
                        farmer1Email,
                        new ProductRequest(
                                "Golden mangoes",
                                new BigDecimal("2.00"),
                                "USD",
                                new BigDecimal("30")));
        var closedListing =
                products.create(
                        farmer1Email,
                        new ProductRequest(
                                "Past mangoes",
                                new BigDecimal("2.20"),
                                "USD",
                                new BigDecimal("5")));
        products.close(closedListing.id(), farmer1Email);

        // Buyer permissions: own profile + create orders allowed; farmer/admin/other-buyer forbidden
        mvc.perform(
                        get("/profiles/buyer/{id}", buyer1.getId())
                                .header("Authorization", "Bearer " + buyer1Token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.buyerName").value("Buyer One"));
        mvc.perform(
                        get("/profiles/buyer/{id}", buyer2.getId())
                                .header("Authorization", "Bearer " + buyer1Token))
                .andExpect(status().isForbidden());
        mvc.perform(
                        post("/orders")
                                .header("Authorization", "Bearer " + buyer1Token)
                                .contentType(MediaType.APPLICATION_JSON)
                                .content(
                                        """
                                        {"productId":"%s","quantity":2}
                                        """
                                                .formatted(listing.id())))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("REQUESTED"));
        mvc.perform(get("/listings/mine").header("Authorization", "Bearer " + buyer1Token))
                .andExpect(status().isForbidden());
        mvc.perform(
                        post("/listings")
                                .header("Authorization", "Bearer " + buyer1Token)
                                .contentType(MediaType.APPLICATION_JSON)
                                .content(
                                        """
                                        {"title":"Unauthorized","price":1,"currency":"USD","availableQty":1}
                                        """))
                .andExpect(status().isForbidden());
        mvc.perform(get("/farmer/sales").header("Authorization", "Bearer " + buyer1Token))
                .andExpect(status().isForbidden());
        mvc.perform(get("/admin/dashboard").header("Authorization", "Bearer " + buyer1Token))
                .andExpect(status().isForbidden());
        mvc.perform(
                        get("/listings/{id}", closedListing.id())
                                .header("Authorization", "Bearer " + buyer1Token))
                .andExpect(status().isNotFound());

        // Farmer permissions: own listings/sales/closed listing allowed; other farmer's listing, buyer orders, buyer profiles, admin forbidden
        mvc.perform(get("/listings/mine").header("Authorization", "Bearer " + farmer1Token))
                .andExpect(status().isOk());
        mvc.perform(
                        get("/listings/{id}", closedListing.id())
                                .header("Authorization", "Bearer " + farmer1Token))
                .andExpect(status().isOk());
        mvc.perform(get("/farmer/sales").header("Authorization", "Bearer " + farmer1Token))
                .andExpect(status().isOk());
        mvc.perform(
                        patch("/listings/{id}", listing.id())
                                .header("Authorization", "Bearer " + farmer2Token)
                                .contentType(MediaType.APPLICATION_JSON)
                                .content(
                                        """
                                        {"title":"Hijacked","price":99,"currency":"USD","availableQty":1}
                                        """))
                .andExpect(status().isForbidden());
        mvc.perform(
                        post("/listings/{id}/close", listing.id())
                                .header("Authorization", "Bearer " + farmer2Token))
                .andExpect(status().isForbidden());
        mvc.perform(
                        post("/orders")
                                .header("Authorization", "Bearer " + farmer1Token)
                                .contentType(MediaType.APPLICATION_JSON)
                                .content(
                                        """
                                        {"productId":"%s","quantity":1}
                                        """
                                                .formatted(listing.id())))
                .andExpect(status().isForbidden());
        mvc.perform(
                        get("/profiles/buyer/{id}", buyer1.getId())
                                .header("Authorization", "Bearer " + farmer1Token))
                .andExpect(status().isForbidden());
        mvc.perform(
                        put("/profiles/buyer")
                                .header("Authorization", "Bearer " + farmer1Token)
                                .contentType(MediaType.APPLICATION_JSON)
                                .content("{\"buyerName\":\"Wrong\",\"buyerType\":\"Retail\"}"))
                .andExpect(status().isForbidden());
        mvc.perform(get("/admin/users").header("Authorization", "Bearer " + farmer1Token))
                .andExpect(status().isForbidden());

        // Admin permissions: admin endpoints & inactive catalog allowed; farmer listing creation & buyer order creation forbidden
        mvc.perform(get("/admin/dashboard").header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk());
        mvc.perform(get("/admin/users").header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk());
        mvc.perform(get("/admin/listings").header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk());
        mvc.perform(get("/admin/orders").header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk());
        mvc.perform(get("/admin/reports").header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk());
        mvc.perform(
                        get("/catalog/categories")
                                .param("active", "false")
                                .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[*].nameEn", hasItem("ArchivedFruit")));
        mvc.perform(
                        get("/profiles/buyer/{id}", buyer2.getId())
                                .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk());
        mvc.perform(
                        post("/orders")
                                .header("Authorization", "Bearer " + adminToken)
                                .contentType(MediaType.APPLICATION_JSON)
                                .content(
                                        """
                                        {"productId":"%s","quantity":1}
                                        """
                                                .formatted(listing.id())))
                .andExpect(status().isForbidden());
        mvc.perform(
                        post("/listings")
                                .header("Authorization", "Bearer " + adminToken)
                                .contentType(MediaType.APPLICATION_JSON)
                                .content(
                                        """
                                        {"title":"Admin item","price":1,"currency":"USD","availableQty":1}
                                        """))
                .andExpect(status().isForbidden());

        // Invalid token returns 401 on protected endpoint
        mvc.perform(
                        get("/users/me")
                                .header("Authorization", "Bearer invalid.jwt.token"))
                .andExpect(status().isUnauthorized());

        // Unknown buyer UUID as buyer2 returns 403 (ownership enforced before existence leak)
        mvc.perform(
                        get("/profiles/buyer/{id}", UUID.randomUUID())
                                .header("Authorization", "Bearer " + buyer2Token))
                .andExpect(status().isForbidden());
    }
}
