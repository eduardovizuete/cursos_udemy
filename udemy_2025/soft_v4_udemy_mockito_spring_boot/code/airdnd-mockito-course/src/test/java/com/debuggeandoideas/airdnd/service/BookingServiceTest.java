package com.debuggeandoideas.airdnd.service;

import com.debuggeandoideas.airdnd.Services.BookingService;
import com.debuggeandoideas.airdnd.Services.PaymentService;
import com.debuggeandoideas.airdnd.Services.RoomService;
import com.debuggeandoideas.airdnd.dto.BookingDto;
import com.debuggeandoideas.airdnd.dto.RoomDto;
import com.debuggeandoideas.airdnd.helpers.MailHelper;
import com.debuggeandoideas.airdnd.repositories.BookingRepository;
import com.debuggeandoideas.airdnd.utils.CurrencyConverter;
import com.debuggeandoideas.airdnd.utils.DataDummy;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.api.function.Executable;
import org.mockito.ArgumentCaptor;
import org.mockito.Captor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.MockedStatic;
import org.mockito.Spy;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyDouble;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.*;
import static org.mockito.BDDMockito.*;

import java.util.Collections;
import java.util.List;
import java.util.UUID;

@ExtendWith(MockitoExtension.class)
public class BookingServiceTest {

    @Mock
    private PaymentService paymentServiceMock;
    @Mock
    private RoomService roomServiceMock;
    @Spy
    private BookingRepository bookingRepositoryMock;
    @Mock
    private MailHelper mailHelperMock;

    @InjectMocks
    private BookingService bookingService;

    @Captor
    private ArgumentCaptor<String> stringCapture;

    @Test
    @DisplayName("Should return available place count")
    void getAvailablePlaceCount() {
        when(roomServiceMock.findAllAvailableRooms())
                .thenReturn(DataDummy.default_rooms_list)
                .thenReturn(Collections.emptyList())
                .thenReturn(DataDummy.single_rooms_list);

        var expected1 = 14;
        var expected2 = 0;
        var expected3 = 5;

        var result1 = this.bookingService.getAvailablePlaceCount();
        var result2 = this.bookingService.getAvailablePlaceCount();
        var result3 = this.bookingService.getAvailablePlaceCount();

        assertAll(
            () -> assertEquals(expected1, result1),
            () -> assertEquals(expected2, result2),
            () -> assertEquals(expected3, result3)
        );
    }

    @Test
    @DisplayName("Should book a room")
    void bookingHappyPath() {
        final var roomId = UUID.randomUUID().toString();

        // Si se llama al metodo real
        //when(roomServiceMock.findAvailableRoom(DataDummy.default_booking_req_1))
        //    .thenReturn(DataDummy.default_rooms_list.get(0));

        // No se llama al metodo real
        doReturn(DataDummy.default_rooms_list.get(0))
            .when(roomServiceMock)
            .findAvailableRoom(DataDummy.default_booking_req_1);    

        // Si se llama al metodo real    
        //when(bookingRepositoryMock.save(DataDummy.default_booking_req_1))
        //    .thenReturn(roomId);

        // No se llama al metodo real
        doReturn(roomId)
            .when(bookingRepositoryMock)
            .save(DataDummy.default_booking_req_1);

        doNothing()
            .when(roomServiceMock)
            .bookRoom(anyString());
        
        doNothing()
            .when(mailHelperMock)
            .sendMail(anyString(), anyString());

        var result = this.bookingService.booking(DataDummy.default_booking_req_1);

        assertEquals(roomId, result);
        verify(roomServiceMock, times(1))
            .findAvailableRoom(any(BookingDto.class));
        verify(bookingRepositoryMock, times(1))
            .save(any(BookingDto.class));
        verify(roomServiceMock, times(1))
            .bookRoom(anyString());
        verify(mailHelperMock, times(1))
            .sendMail(anyString(), anyString());
    }

    @Test
    @DisplayName("booking unhappy path should works")
    void bookingUnhappyPath() {
        doReturn(DataDummy.default_rooms_list.get(0))
            .when(roomServiceMock)
            .findAvailableRoom(DataDummy.default_booking_req_2);
        
        // completamente mock
        //doThrow(new IllegalArgumentException("Max 3 guest"))
        //    .when(paymentServiceMock)
        //    .pay(any(BookingDto.class), anyDouble());

        doThrow(new IllegalArgumentException("Max 3 guest"))
            .when(paymentServiceMock)
            .pay(eq(DataDummy.default_booking_req_2), eq(320.0));

        // parcialmente mock
        //when(paymentServiceMock.pay(any(BookingDto.class), anyDouble()))
        //    .thenThrow(new IllegalArgumentException("Max 3 guest"));

        Executable executable = () -> this.bookingService.booking(DataDummy.default_booking_req_2);
        assertThrows(IllegalArgumentException.class, executable);
    }

     @Test
    @DisplayName("unbook should works")
    void unbook() {
        var id1 = "id1";
        var id2 = "id2";

        var bookingRes1 = DataDummy.default_booking_req_1;
        bookingRes1.setRoom(DataDummy.default_rooms_list.get(3));

        var bookingRes2 = DataDummy.default_booking_req_2;
        bookingRes2.setRoom(DataDummy.default_rooms_list.get(4));

        when(bookingRepositoryMock.findById(anyString()))
            .thenReturn(bookingRes1)
            .thenReturn(bookingRes2);

        doNothing()
            .when(roomServiceMock)
            .unbookRoom(anyString());

        doNothing()
            .when(bookingRepositoryMock)
            .deleteById(anyString());    

        this.bookingService.unbook(id1);
        this.bookingService.unbook(id2);

        verify(roomServiceMock, times(2))
            .unbookRoom(anyString());
        verify(bookingRepositoryMock, times(2))
            .deleteById(anyString());
        verify(bookingRepositoryMock, times(2))
            .findById(stringCapture.capture());
            
        System.out.println("captured argument: " + stringCapture.getAllValues());

        assertEquals(List.of("id1", "id2"), stringCapture.getAllValues());
    }

    @Test
    @DisplayName("currencyconverter should works")
    void currencyConverter() {
        try (MockedStatic<CurrencyConverter> mockStatic = mockStatic(CurrencyConverter.class)) {
            final var expected = 900.0;

            mockStatic.when(() -> CurrencyConverter.toMx(anyDouble()))
                .thenReturn(expected);

            final var result = this.bookingService.calculateInMxn(DataDummy.default_booking_req_1);
            assertEquals(expected, result);
        }
    }

    @Test
    void shouldCountAvailablePlaces() {
        // given
        given(roomServiceMock.findAllAvailableRooms())
            .willReturn(Collections.singletonList(new RoomDto("A1", 2)));

        var expected = 2;
        // when
        var response = this.bookingService.getAvailablePlaceCount();
        
        // then
        then(roomServiceMock)
            .should(times(1))
            .findAllAvailableRooms();
        
        assertEquals(expected, response);
    }

}
