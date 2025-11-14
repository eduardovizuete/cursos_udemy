package com.debuggeando_ideas.music_app.controller;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

import com.debuggeando_ideas.music_app.DataDummy;
import com.debuggeando_ideas.music_app.service.IAlbumService;
import com.fasterxml.jackson.databind.ObjectMapper;

import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

public class AlbumControllerTest extends AlbumControllerSpec {

    @Autowired
    MockMvc mockMvc;

    @MockBean
    IAlbumService albumServiceMock;

    ObjectMapper objectMapper;

    private static final Long VALID_ID = 1L;
    private static final String RESOURCE_PATH = "/v1/album";

    @BeforeEach
    public void init() {
        objectMapper = new ObjectMapper();
    }

    @BeforeEach
    public void setupMocks() {
        when(albumServiceMock.findById(eq(VALID_ID)))
                .thenReturn(DataDummy.ALBUM_DTO);

        when(albumServiceMock.save(eq(DataDummy.ALBUM_DTO)))
                .thenReturn(DataDummy.ALBUM_DTO);
    }

    @Test
    @DisplayName("call findByid should works")
    public void findById() throws Exception {
        final var uri = RESOURCE_PATH + "/" + VALID_ID;
        mockMvc.perform(
                get(uri).contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(content().contentType(MediaType.APPLICATION_JSON))
                .andExpect(jsonPath("$.name").value(DataDummy.ALBUM_DTO.getName()))
                .andExpect(jsonPath("$.autor").value(DataDummy.ALBUM_DTO.getAutor()))
                .andExpect(jsonPath("$.price").value(DataDummy.ALBUM_DTO.getPrice()));

        verify(albumServiceMock, times(1)).findById(eq(VALID_ID));
    }

    @Test
    @DisplayName("call save should works")
    public void save() throws Exception {
        mockMvc.perform(
                post(RESOURCE_PATH)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(DataDummy.ALBUM_DTO)))
                .andExpect(status().isCreated());
        verify(albumServiceMock, times(1))
                .save(eq(DataDummy.ALBUM_DTO));
    }

    @Test
    @DisplayName("call update should works")
    public void update() throws Exception {
        final var uri = RESOURCE_PATH + "/" + VALID_ID;
        final var albumToUpdate = DataDummy.ALBUM_DTO;
        albumToUpdate.setAutor("Autor updated");

        when(albumServiceMock.update(eq(albumToUpdate), eq(VALID_ID)))
                .thenReturn(albumToUpdate);

        mockMvc.perform(
                put(uri)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(albumToUpdate)))
                .andExpect(status().isOk())
                .andExpect(content().contentType(MediaType.APPLICATION_JSON))
                .andExpect(jsonPath("$.autor").value(albumToUpdate.getAutor()));

        verify(albumServiceMock, times(1))
                .update(eq(albumToUpdate), eq(VALID_ID));
    }

    @Test
    @DisplayName("call delete should works")
    public void delete() throws Exception {
        final var uri = RESOURCE_PATH + "/" + VALID_ID;

        mockMvc.perform(MockMvcRequestBuilders.delete(uri))
                .andExpect(status().isNoContent());
        
        verify(albumServiceMock, times(1))
                .delete(eq(VALID_ID));
    }

}
