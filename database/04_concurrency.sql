USE booking_engine;
-- Single-seat demonstration. Run in two separate sessions on fresh sample data.
-- All production writers must lock inventory rows in ascending (show_id,seat_id)
-- order before locking booking rows. Never wait for payment inside a transaction.
SET @user_id=1;
START TRANSACTION;
SELECT booking_id INTO @owner FROM show_seats WHERE show_id=1001 AND seat_id=1 FOR UPDATE;
INSERT INTO bookings(user_id,status,expires_at)
SELECT @user_id,'HELD',UTC_TIMESTAMP(6)+INTERVAL 5 MINUTE WHERE @owner IS NULL;
SET @created=ROW_COUNT();
SET @booking_id=LAST_INSERT_ID();
UPDATE show_seats SET booking_id=@booking_id WHERE show_id=1001 AND seat_id=1 AND booking_id IS NULL AND @created=1;
INSERT INTO booking_items(booking_id,show_id,seat_id,agreed_price)
SELECT @booking_id,show_id,seat_id,price FROM show_seats WHERE show_id=1001 AND seat_id=1 AND @created=1;
COMMIT;
SELECT @created AS hold_acquired;
-- Expiry and confirmation require the multi-row transaction protocol in the design document.
