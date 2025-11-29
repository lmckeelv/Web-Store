<!DOCTYPE html>
<html>
<head>
<title>Nathan and Laura's Grocery — Checkout</title>
<link rel="stylesheet" href="css/styles.css">
</head>

<!-- Deep blue background -->
<body class="home-body">

<div class="page-wrap" style="max-width: 600px;">

    <h1>Checkout</h1>
    <p>Please enter your customer ID to complete your order.</p>

    <form method="get" action="order.jsp" class="checkout-form">

        <label for="customerId" style="font-weight: 600; color: var(--deep-blue);">
            Customer ID
        </label>

        <input type="text" id="customerId" name="customerId" 
               class="checkout-input"
               placeholder="Enter your customer ID" required>

        <div class="button-row" style="margin-top: 25px;">
            <input type="submit" value="Submit" class="btn-primary">
            <a href="listprod.jsp" class="btn-secondary">Cancel</a>
        </div>

    </form>

</div>

</body>
</html>
