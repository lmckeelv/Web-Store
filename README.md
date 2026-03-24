# The Web Store
> *Your online shop for tarantulas and everyday spider essentials.*

A full-stack e-commerce web application built for COSC 304: Introduction to Databases at UBC Okanagan. The Web Store connects arthropod lovers with captive-bred tarantulas, built with a focus on ethical, legal, and sustainable spider-keeping across Canada.

**Final Score: 65/50** (with bonus marks)

---

## Tech Stack

- **Backend:** Java JSP, Microsoft SQL Server
- **Frontend:** HTML, CSS, JavaScript
- **Infrastructure:** Docker (local dev), DigitalOcean (cloud deployment)
- **Course:** COSC 304 — Dr. Ramon Lawrence, UBCO — December 2025

---

## Features

### Shopping
- Browse and search products by name and category
- Product detail pages with images and descriptions
- Add to cart, view cart, and checkout with customer ID
- Shopping cart persists between sessions (stored in database)

### User Accounts
- Create and edit accounts with full data validation
- Login/logout with personalized homepage and header
- Order history for logged-in users
- Product reviews — restricted to verified purchasers, one review per item

### Admin Portal
- Secured admin login
- Dashboard with daily sales graph
- Full product management: add, edit, delete, with image support
- Customer list and order management

### Hosting
- Deployed on a DigitalOcean cloud droplet

---

## Project Structure

```
java/
├── shop/         # Core storefront JSPs (product listing, cart, checkout, reviews)
├── admin/        # Admin portal (dashboard, customer/product/sales management)
└── ...
```

---

## Authors

**Laura McKeel Viciana & Nathan Worth** — Group 18  
Built on starter code provided by Dr. Ramon Lawrence, COSC 304, UBCO.